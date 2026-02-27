# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Race do
  subject(:race) { build(:race) }

  describe 'validations' do
    it { is_expected.to be_valid }

    it 'requires a name' do
      race.name = nil
      expect(race).not_to be_valid
    end

    it 'requires an api_meeting_key' do
      race.api_meeting_key = nil
      expect(race).not_to be_valid
    end

    it 'requires a unique api_meeting_key' do
      create(:race, api_meeting_key: 1229)
      race.api_meeting_key = 1229
      expect(race).not_to be_valid
    end
  end

  describe 'associations' do
    it 'belongs to a season' do
      expect(race.season).to be_present
    end

    it 'belongs to a circuit' do
      expect(race.circuit).to be_present
    end

    it 'has many sessions' do
      race = create(:race)
      create(:session, race: race)
      expect(race.sessions.count).to eq(1)
    end
  end
end
