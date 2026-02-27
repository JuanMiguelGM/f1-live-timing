# frozen_string_literal: true

FactoryBot.define do
  factory :team_radio do
    session
    driver
    recording_url { 'https://livetiming.formula1.com/static/2024/TeamRadio/driver_01.mp3' }
    recorded_at { Time.current }
  end
end
