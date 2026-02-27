# frozen_string_literal: true

require 'concurrent'

class LiveSessionPoller
  TIMING_INTERVAL = 5 # seconds between timing/position polls
  LOG_TAG = '[LiveSessionPoller]'

  attr_reader :session

  def initialize(session, client: OpenF1Client.new)
    @session = session
    @client = client
    @timing_sync = Sync::TimingSync.new(client: @client)
    @positions_sync = Sync::PositionsSync.new(client: @client)
    @race_control_sync = Sync::RaceControlSync.new(client: @client)
    @weather_sync = Sync::WeatherSync.new(client: @client)
    @team_radio_sync = Sync::TeamRadioSync.new(client: @client)
    @running = false
    @task = nil
  end

  def start
    return if @running

    @running = true
    Rails.logger.info "#{LOG_TAG} Starting poller for session #{@session.id} (#{@session.session_type})"

    @task = Concurrent::TimerTask.new(execution_interval: TIMING_INTERVAL) do
      poll_and_broadcast
    end
    @task.execute
  end

  def stop
    return unless @running

    @running = false
    @task&.shutdown
    Rails.logger.info "#{LOG_TAG} Stopped poller for session #{@session.id}"
  end

  def running?
    @running
  end

  private

  def poll_and_broadcast
    poll_timing
    poll_positions
    poll_race_control
    poll_weather
    poll_team_radio
  rescue OpenF1Client::ApiError => e
    Rails.logger.warn "#{LOG_TAG} API error for session #{@session.id}: #{e.message}"
  rescue StandardError => e
    Rails.logger.error "#{LOG_TAG} Unexpected error for session #{@session.id}: #{e.message}"
  end

  def poll_timing
    @timing_sync.call(session: @session)
    entries = @session.timing_entries.includes(driver: :team).by_position
    broadcast(:timing_update, entries: entries.map { |e| timing_entry_data(e) })
  end

  def poll_positions
    @positions_sync.call(session: @session)
    car_positions = @session.car_positions.includes(driver: :team)
    broadcast(:position_update, positions: car_positions.map { |cp| car_position_data(cp) })
  end

  def broadcast(type, payload)
    SessionChannel.broadcast_to(@session, { type: type, **payload })
  end

  def timing_entry_data(entry)
    driver = entry.driver
    {
      driver_number: driver.number,
      driver_acronym: driver.name_acronym,
      team_colour: driver.team.colour,
      position: entry.position,
      gap_to_leader: entry.gap_to_leader,
      interval: entry.interval,
      last_lap_time: entry.last_lap_time,
      best_lap_time: entry.best_lap_time,
      sector_1_time: entry.sector_1_time,
      sector_2_time: entry.sector_2_time,
      sector_3_time: entry.sector_3_time,
      tire_compound: entry.tire_compound,
      tire_age: entry.tire_age,
      pit_stop_count: entry.pit_stop_count,
      speed_trap: entry.speed_trap
    }
  end

  def car_position_data(car_pos)
    {
      driver_number: car_pos.driver.number,
      driver_acronym: car_pos.driver.name_acronym,
      team_colour: car_pos.driver.team.colour,
      x: car_pos.x,
      y: car_pos.y,
      z: car_pos.z
    }
  end

  def poll_race_control
    @race_control_sync.call(session: @session)
    messages = @session.race_control_messages.by_time.limit(20)
    latest_flag = @session.race_control_messages.flags_only.by_time.first
    broadcast(:race_control_update,
              messages: messages.map { |m| race_control_data(m) },
              current_flag: latest_flag&.flag)
  end

  def poll_weather
    @weather_sync.call(session: @session)
    snapshot = @session.weather_snapshots.latest.first
    return unless snapshot

    broadcast(:weather_update, weather: weather_data(snapshot))
  end

  def poll_team_radio
    @team_radio_sync.call(session: @session)
    radios = @session.team_radios.includes(driver: :team).by_time.limit(10)
    broadcast(:team_radio_update, radios: radios.map { |r| team_radio_data(r) })
  end

  def race_control_data(msg)
    {
      category: msg.category,
      flag: msg.flag,
      scope: msg.scope,
      sector: msg.sector,
      message: msg.message,
      recorded_at: msg.recorded_at&.iso8601
    }
  end

  def weather_data(snapshot)
    {
      air_temperature: snapshot.air_temperature,
      track_temperature: snapshot.track_temperature,
      humidity: snapshot.humidity,
      wind_speed: snapshot.wind_speed,
      wind_direction: snapshot.wind_direction,
      rainfall: snapshot.rainfall
    }
  end

  def team_radio_data(radio)
    {
      driver_number: radio.driver.number,
      driver_acronym: radio.driver.name_acronym,
      team_colour: radio.driver.team.colour,
      recording_url: radio.recording_url,
      recorded_at: radio.recorded_at&.iso8601
    }
  end
end
