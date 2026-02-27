# frozen_string_literal: true

class TimingEntry < ApplicationRecord
  belongs_to :session
  belongs_to :driver

  validates :driver_id, uniqueness: { scope: :session_id }

  scope :by_position, -> { order(:position) }
end
