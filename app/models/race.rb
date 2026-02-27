# frozen_string_literal: true

class Race < ApplicationRecord
  belongs_to :season
  belongs_to :circuit

  has_many :sessions, dependent: :destroy

  validates :name, presence: true
  validates :api_meeting_key, presence: true, uniqueness: true
end
