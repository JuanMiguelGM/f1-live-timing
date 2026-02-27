# frozen_string_literal: true

class Driver < ApplicationRecord
  belongs_to :team

  has_many :timing_entries, dependent: :destroy
  has_many :car_positions, dependent: :destroy
  has_many :team_radios, dependent: :destroy

  validates :number, presence: true
  validates :full_name, presence: true
  validates :name_acronym, presence: true
end
