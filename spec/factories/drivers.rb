# frozen_string_literal: true

FactoryBot.define do
  factory :driver do
    sequence(:number) { |n| n }
    sequence(:full_name) { |n| "Driver #{n}" }
    sequence(:name_acronym) { |n| "D#{format('%02d', n)}" }
    team
  end
end
