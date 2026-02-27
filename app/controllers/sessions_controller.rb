# frozen_string_literal: true

class SessionsController < ApplicationController
  before_action :set_session

  def show
    @timing_entries = @session.timing_entries.includes(driver: :team).by_position
    @car_positions = @session.car_positions.includes(driver: :team)
    @race = @session.race
    @weather = @session.weather_snapshots.latest.first
    @race_control_messages = @session.race_control_messages.by_time.limit(20)
    @team_radios = @session.team_radios.includes(driver: :team).by_time.limit(10)
  end

  def timing_data
    entries = @session.timing_entries.includes(driver: :team).by_position

    render json: entries.map { |e| timing_entry_json(e) }
  end

  def positions
    car_positions = @session.car_positions.includes(driver: :team)

    render json: car_positions.map { |cp| car_position_json(cp) }
  end

  private

  def set_session
    @session = Session.includes(race: :circuit).find(params[:id])
  end

  def timing_entry_json(entry)
    driver = entry.driver
    {
      driver_number: driver.number,
      driver_acronym: driver.name_acronym,
      team_colour: driver.team.colour,
      **timing_fields(entry),
      **sector_fields(entry),
      tire_compound: entry.tire_compound,
      tire_age: entry.tire_age,
      pit_stop_count: entry.pit_stop_count,
      speed_trap: entry.speed_trap
    }
  end

  def timing_fields(entry)
    {
      position: entry.position, gap_to_leader: entry.gap_to_leader,
      interval: entry.interval, last_lap_time: entry.last_lap_time,
      best_lap_time: entry.best_lap_time
    }
  end

  def sector_fields(entry)
    (1..3).each_with_object({}) do |s, hash|
      hash[:"sector_#{s}_time"] = entry.send(:"sector_#{s}_time")
      hash[:"sector_#{s}_pb"] = entry.send(:"sector_#{s}_pb")
      hash[:"sector_#{s}_sb"] = entry.send(:"sector_#{s}_sb")
    end
  end

  def car_position_json(car_pos)
    {
      driver_number: car_pos.driver.number,
      driver_acronym: car_pos.driver.name_acronym,
      team_colour: car_pos.driver.team.colour,
      x: car_pos.x, y: car_pos.y, z: car_pos.z
    }
  end
end
