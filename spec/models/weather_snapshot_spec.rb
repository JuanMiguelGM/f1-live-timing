# frozen_string_literal: true

require 'rails_helper'

RSpec.describe WeatherSnapshot do
  subject(:snapshot) { build(:weather_snapshot) }

  describe 'validations' do
    it { is_expected.to be_valid }

    it 'requires recorded_at' do
      snapshot.recorded_at = nil
      expect(snapshot).not_to be_valid
    end
  end

  describe 'associations' do
    it 'belongs to a session' do
      expect(snapshot.session).to be_a(Session)
    end
  end

  describe 'scopes' do
    it 'returns the latest snapshot' do
      session = create(:session)
      create(:weather_snapshot, session: session, recorded_at: 1.hour.ago)
      recent = create(:weather_snapshot, session: session, recorded_at: Time.current)

      expect(described_class.latest.first).to eq(recent)
    end
  end
end
