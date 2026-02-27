# frozen_string_literal: true

class Season < ApplicationRecord
  has_many :races, dependent: :destroy

  validates :year, presence: true, uniqueness: true
end
