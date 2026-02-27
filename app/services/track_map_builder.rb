# frozen_string_literal: true

class TrackMapBuilder
  MIN_LAP_POINTS = 100
  MAX_SIMPLIFIED_POINTS = 120
  CLOSE_THRESHOLD_RATIO = 0.05
  MIN_TRAVEL_RATIO = 0.6

  SEED_FILE = Rails.root.join('db/track_coordinates.json')

  def initialize(client: OpenF1Client.new)
    @client = client
  end

  def call(session:, force: false)
    circuit = session.race.circuit
    return circuit if !force && circuit.track_coordinates_json.present?

    # Try seed data first, fall back to API
    raw_points = load_seed_points(circuit.api_key)
    if raw_points.nil?
      driver = Driver.first
      return circuit unless driver

      locations = fetch_locations(session, driver)
      return circuit if locations.empty?

      raw_points = extract_single_lap(locations)
    end

    return circuit if raw_points.length < MIN_LAP_POINTS

    build_track_map(circuit, raw_points)
  end

  def self.rebuild_all_from_seed
    seed_data = load_seed_file
    return if seed_data.nil?

    builder = new
    Circuit.find_each do |circuit|
      entry = seed_data[circuit.api_key.to_s]
      unless entry
        yield(:skip, circuit, 'no seed data') if block_given?
        next
      end

      points = entry['points'].map { |p| { x: p['x'].to_f, y: p['y'].to_f } }
      if points.length < MIN_LAP_POINTS
        yield(:skip, circuit, 'too few points') if block_given?
        next
      end

      builder.send(:build_track_map, circuit, points)
      yield(:ok, circuit, nil) if block_given?
    end
  end

  def self.load_seed_file
    return nil unless SEED_FILE.exist?

    JSON.parse(SEED_FILE.read)
  end

  private

  def build_track_map(circuit, raw_points)
    simplified = rdp_simplify(raw_points, adaptive_tolerance(raw_points))
    normalized = normalize_coordinates(simplified)

    circuit.update!(
      track_coordinates_json: normalized.to_json,
      svg_data: SvgPathBuilder.new(normalized).build
    )

    circuit
  end

  def load_seed_points(circuit_api_key)
    seed_data = self.class.load_seed_file
    return nil if seed_data.nil?

    entry = seed_data[circuit_api_key.to_s]
    return nil unless entry

    entry['points'].map { |p| { x: p['x'].to_f, y: p['y'].to_f } }
  end

  def fetch_locations(session, driver)
    all_locations = []
    page_size = 500
    offset = 0

    loop do
      page = @client.locations(
        session_key: session.api_session_key,
        driver_number: driver.number,
        'x>=' => 1,
        offset: offset,
        limit: page_size
      )
      break if page.empty?

      all_locations.concat(page)
      break if page.size < page_size
      break if all_locations.size >= 2000

      offset += page_size
    end

    all_locations
  end

  def extract_single_lap(locations)
    points = locations.map { |loc| { x: loc['x'].to_f, y: loc['y'].to_f } }
    return points if points.length < MIN_LAP_POINTS

    start = points.first
    track_extent = Geometry.extent(points)
    close_dist = track_extent * CLOSE_THRESHOLD_RATIO
    min_travel = track_extent * MIN_TRAVEL_RATIO
    cumulative_dist = 0.0

    (1...points.length).each do |i|
      cumulative_dist += Geometry.distance(points[i - 1], points[i])
      next unless cumulative_dist > min_travel && i >= MIN_LAP_POINTS

      return points[0..i] if Geometry.distance(points[i], start) < close_dist
    end

    points[0, [points.length, 400].min]
  end

  def rdp_simplify(points, epsilon)
    return points if points.length <= 2

    dmax = 0.0
    index = 0

    (1...(points.length - 1)).each do |i|
      dist = Geometry.perpendicular_distance(points[i], points.first, points.last)
      if dist > dmax
        dmax = dist
        index = i
      end
    end

    if dmax > epsilon
      left = rdp_simplify(points[0..index], epsilon)
      right = rdp_simplify(points[index..], epsilon)
      left[0...-1] + right
    else
      [points.first, points.last]
    end
  end

  def adaptive_tolerance(points)
    extent = Geometry.extent(points)
    low = extent * 0.001
    high = extent * 0.1

    10.times do
      mid = (low + high) / 2.0
      count = rdp_simplify(points, mid).length
      if count > MAX_SIMPLIFIED_POINTS
        low = mid
      else
        high = mid
      end
    end

    (low + high) / 2.0
  end

  def normalize_coordinates(coordinates)
    xs = coordinates.pluck(:x)
    ys = coordinates.pluck(:y)
    min_x = xs.min
    min_y = ys.min
    scale = [xs.max - min_x, ys.max - min_y].max
    return coordinates if scale.zero?

    padding = 50
    view_size = 800.0

    coordinates.map do |coord|
      {
        x: padding + ((coord[:x] - min_x).to_f / scale * view_size),
        y: padding + ((coord[:y] - min_y).to_f / scale * view_size)
      }
    end
  end
end
