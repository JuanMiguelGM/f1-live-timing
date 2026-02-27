# frozen_string_literal: true

FactoryBot.define do
  factory :race do
    sequence(:api_meeting_key) { |n| 1000 + n }
    sequence(:name) { |n| "Grand Prix #{n}" }
    official_name { "FORMULA 1 #{name.upcase}" }
    start_date { Date.current }
    end_date { Date.current + 2 }
    season
    circuit
  end
end
