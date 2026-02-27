# frozen_string_literal: true

class Circuit < ApplicationRecord
  has_many :races, dependent: :destroy

  validates :name, presence: true
  validates :api_key, presence: true, uniqueness: true
end
