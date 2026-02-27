# frozen_string_literal: true

FactoryBot.define do
  factory :race_control_message do
    session
    category { 'Flag' }
    flag { 'GREEN' }
    scope { 'Track' }
    message { 'GREEN LIGHT - PIT EXIT OPEN' }
    recorded_at { Time.current }
  end
end
