# frozen_string_literal: true

FactoryBot.define do
  factory :car_position do
    session
    driver
    x { 1234.5 }
    y { 5678.9 }
    z { 0.0 }
    recorded_at { Time.current }
  end
end
