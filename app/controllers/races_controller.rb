# frozen_string_literal: true

class RacesController < ApplicationController
  def index
    @season = Season.find_by(year: params[:year] || Time.current.year)
    @races = if @season
               @season.races.includes(:circuit, sessions: { timing_entries: { driver: :team } }).order(:start_date)
             else
               Race.none
             end
  end

  def show
    @race = Race.includes(:circuit, sessions: { timing_entries: { driver: :team } }).find(params[:id])
    @sessions = @race.sessions.order(:start_date)
  end
end
