# frozen_string_literal: true

FactoryBot.define do
  factory :timing_entry do
    session
    driver
    position { 1 }
    gap_to_leader { '0.000' }
    interval { '0.000' }
    last_lap_time { '1:32.456' }
    best_lap_time { '1:31.234' }
    sector_1_time { '28.123' }
    sector_2_time { '38.456' }
    sector_3_time { '22.789' }
    tire_compound { 'SOFT' }
    tire_age { 5 }
    pit_stop_count { 1 }
    speed_trap { 315.0 }
  end
end
