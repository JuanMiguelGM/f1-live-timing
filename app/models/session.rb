# frozen_string_literal: true

class Session < ApplicationRecord
  belongs_to :race

  has_many :timing_entries, dependent: :destroy
  has_many :car_positions, dependent: :destroy
  has_many :race_control_messages, dependent: :destroy
  has_many :weather_snapshots, dependent: :destroy
  has_many :team_radios, dependent: :destroy

  validates :api_session_key, presence: true, uniqueness: true
  validates :session_type, presence: true

  scope :live, -> { where(status: 'live') }
  scope :finished, -> { where(status: 'finished') }
  scope :upcoming, -> { where(status: 'upcoming') }
  scope :by_date, -> { order(start_date: :desc) }
end
