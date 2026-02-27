# frozen_string_literal: true

class TeamRadio < ApplicationRecord
  belongs_to :session
  belongs_to :driver

  validates :recording_url, presence: true
  validates :recorded_at, presence: true

  scope :by_time, -> { order(recorded_at: :desc) }
end
