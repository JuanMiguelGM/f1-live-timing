# frozen_string_literal: true

FactoryBot.define do
  factory :circuit do
    sequence(:api_key) { |n| n }
    sequence(:name) { |n| "Circuit #{n}" }
    short_name { 'Sakhir' }
    country { 'Bahrain' }
  end
end
