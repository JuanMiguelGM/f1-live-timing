# frozen_string_literal: true

class TrackMapBuilder
  def initialize(client: OpenF1Client.new)
    @client = client
  end

  def call(session:)
    circuit = session.race.circuit
    return circuit if circuit.track_coordinates_json.present?

    driver = Driver.first
    return circuit unless driver

    locations = @client.locations(session_key: session.api_session_key, driver_number: driver.number)
    return circuit if locations.empty?

    coordinates = sample_one_lap(locations)
    return circuit if coordinates.empty?

    circuit.update!(
      track_coordinates_json: coordinates.to_json,
      svg_data: build_svg_path(coordinates)
    )

    circuit
  end

  private

  def sample_one_lap(locations)
    valid = locations.select { |l| l['x'] != 0 || l['y'] != 0 }
    return [] if valid.empty?

    sampled = valid.each_slice([valid.size / 300, 1].max).map(&:first)
    sampled.map { |l| { x: l['x'], y: l['y'] } }
  end

  def build_svg_path(coordinates)
    return '' if coordinates.empty?

    bounds = compute_bounds(coordinates)
    normalized = normalize_coordinates(coordinates, bounds)

    points = normalized.map { |c| "#{c[:x].round(1)},#{c[:y].round(1)}" }
    "M #{points.join(' L ')} Z"
  end

  def compute_bounds(coordinates)
    xs = coordinates.pluck(:x)
    ys = coordinates.pluck(:y)
    { min_x: xs.min, max_x: xs.max, min_y: ys.min, max_y: ys.max }
  end

  def normalize_coordinates(coordinates, bounds)
    width = bounds[:max_x] - bounds[:min_x]
    height = bounds[:max_y] - bounds[:min_y]
    scale = [width, height].max
    return coordinates if scale.zero?

    padding = 50
    view_size = 800.0

    coordinates.map do |c|
      {
        x: padding + ((c[:x] - bounds[:min_x]).to_f / scale * view_size),
        y: padding + ((c[:y] - bounds[:min_y]).to_f / scale * view_size)
      }
    end
  end
end
