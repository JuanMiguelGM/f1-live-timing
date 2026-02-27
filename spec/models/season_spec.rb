# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Season do
  subject(:season) { build(:season) }

  describe 'validations' do
    it { is_expected.to be_valid }

    it 'requires a year' do
      season.year = nil
      expect(season).not_to be_valid
    end

    it 'requires a unique year' do
      create(:season, year: 2024)
      season.year = 2024
      expect(season).not_to be_valid
    end
  end

  describe 'associations' do
    it 'has many races' do
      season = create(:season)
      create(:race, season: season)
      expect(season.races.count).to eq(1)
    end
  end
end
