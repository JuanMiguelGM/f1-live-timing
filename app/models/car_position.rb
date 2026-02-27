# frozen_string_literal: true

class CarPosition < ApplicationRecord
  belongs_to :session
  belongs_to :driver

  validates :driver_id, uniqueness: { scope: :session_id }
  validates :x, presence: true
  validates :y, presence: true
end
