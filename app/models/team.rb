# frozen_string_literal: true

class Team < ApplicationRecord
  has_many :drivers, dependent: :destroy

  validates :name, presence: true, uniqueness: true
  validates :colour, presence: true
end
