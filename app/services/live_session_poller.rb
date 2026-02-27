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
end
