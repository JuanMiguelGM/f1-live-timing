# frozen_string_literal: true

FactoryBot.define do
  factory :session do
    sequence(:api_session_key) { |n| 9000 + n }
    session_type { 'Race' }
    status { 'finished' }
    start_date { 2.hours.ago }
    end_date { 1.hour.ago }
    race
  end
end
