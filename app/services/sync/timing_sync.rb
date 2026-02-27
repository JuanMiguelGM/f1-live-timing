# frozen_string_literal: true

module Sync
  class TimingSync
    def initialize(client: OpenF1Client.new)
      @client = client
    end

    def call(session:)
      drivers = Driver.all.index_by(&:number)
      sync_positions_and_intervals(session, drivers)
      sync_laps(session, drivers)
      sync_stints(session, drivers)
    end

    private

    def sync_positions_and_intervals(session, drivers)
      api_positions = fetch_or_skip { @client.positions(session_key: session.api_session_key) }
      return if api_positions.nil?

      latest_positions = {}
      api_positions.each do |pos|
        driver_num = pos['driver_number']
        latest_positions[driver_num] = pos
      end

      latest_positions.each do |driver_num, pos|
        driver = drivers[driver_num]
        next unless driver

        entry = find_or_init_entry(session, driver)
        entry.position = pos['position']
        entry.save!
      end
    end

    def sync_laps(session, drivers)
      all_entries = TimingEntry.where(session: session).to_a

      drivers.each_value do |driver|
        api_laps = fetch_or_skip { @client.laps(session_key: session.api_session_key, driver_number: driver.number) }
        next if api_laps.blank?

        latest_lap = api_laps.last
        best_lap = api_laps.min_by { |l| l['lap_duration'] || Float::INFINITY }

        entry = find_or_init_entry(session, driver)
        entry.assign_attributes(
          last_lap_time: format_duration(latest_lap['lap_duration']),
          best_lap_time: format_duration(best_lap['lap_duration']),
          sector_1_time: format_duration(latest_lap['duration_sector_1']),
          sector_2_time: format_duration(latest_lap['duration_sector_2']),
          sector_3_time: format_duration(latest_lap['duration_sector_3']),
          speed_trap: latest_lap['st_speed']
        )
        compute_personal_and_session_bests(entry, api_laps, all_entries)
        entry.save!
      end
    end

    def sync_stints(session, drivers)
      drivers.each_value do |driver|
        api_stints = fetch_or_skip do
          @client.stints(session_key: session.api_session_key, driver_number: driver.number)
        end
        next if api_stints.blank?

        latest_stint = api_stints.last
        entry = find_or_init_entry(session, driver)
        entry.assign_attributes(
          tire_compound: latest_stint['compound'],
          tire_age: compute_tire_age(latest_stint),
          pit_stop_count: [api_stints.size - 1, 0].max
        )
        entry.save!
      end
    end

    def find_or_init_entry(session, driver)
      TimingEntry.find_or_initialize_by(session: session, driver: driver)
    end

    def compute_tire_age(stint)
      age_at_start = stint['tyre_age_at_start'] || 0
      laps_in_stint = (stint['lap_end'] || 0) - (stint['lap_start'] || 0)
      age_at_start + [laps_in_stint, 0].max
    end

    def compute_personal_and_session_bests(entry, driver_laps, all_entries)
      other_entries = all_entries.reject { |e| e.driver_id == entry.driver_id }

      (1..3).each do |sector|
        current = parse_sector(entry.send(:"sector_#{sector}_time"))
        driver_best = driver_laps.filter_map { |l| l["duration_sector_#{sector}"] }.min
        session_best = other_entries.filter_map { |e| parse_sector(e.send(:"sector_#{sector}_time")) }.min

        entry.send(:"sector_#{sector}_pb=", current.present? && driver_best.present? && current <= driver_best)
        entry.send(:"sector_#{sector}_sb=", current.present? && (session_best.nil? || current <= session_best))
      end
    end

    def format_duration(seconds)
      return nil if seconds.nil?

      mins = (seconds / 60).to_i
      secs = seconds % 60
      if mins.positive?
        format('%d:%06.3f', mins, secs)
      else
        format('%.3f', secs)
      end
    end

    def parse_sector(time_str)
      return nil if time_str.blank?

      time_str.to_f
    end

    def fetch_or_skip
      yield
    rescue OpenF1Client::ApiError
      nil
    end
  end
end
