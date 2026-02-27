# frozen_string_literal: true

class DashboardController < ApplicationController
  def show
    @session = find_live_session

    if @session
      load_live_session_data
    else
      load_off_session_data
    end
  end

  private

  def find_live_session
    Session.live.includes(race: :circuit).order(start_date: :desc).first
  end

  def load_live_session_data
    @race = @session.race
    @timing_entries = @session.timing_entries.includes(driver: :team).by_position
    @car_positions = @session.car_positions.includes(driver: :team)
  end

  def load_off_session_data
    @last_session = Session.finished.includes(race: :circuit).order(start_date: :desc).first
    @next_session = Session.upcoming.includes(race: :circuit).order(start_date: :asc).first

    @last_results = @last_session.timing_entries.includes(driver: :team).by_position.limit(10) if @last_session

    @timing_entries = TimingEntry.none
    @car_positions = CarPosition.none
  end
end
