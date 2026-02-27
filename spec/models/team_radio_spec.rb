# frozen_string_literal: true

require 'rails_helper'

RSpec.describe TeamRadio do
  subject(:radio) { build(:team_radio) }

  describe 'validations' do
    it { is_expected.to be_valid }

    it 'requires a recording_url' do
      radio.recording_url = nil
      expect(radio).not_to be_valid
    end

    it 'requires recorded_at' do
      radio.recorded_at = nil
      expect(radio).not_to be_valid
    end
  end

  describe 'associations' do
    it 'belongs to a session' do
      expect(radio.session).to be_a(Session)
    end

    it 'belongs to a driver' do
      expect(radio.driver).to be_a(Driver)
    end
  end

  describe 'scopes' do
    it 'orders by time descending' do
      session = create(:session)
      driver = create(:driver)
      old = create(:team_radio, session: session, driver: driver, recorded_at: 1.hour.ago)
      recent = create(:team_radio, session: session, driver: driver, recorded_at: Time.current)

      expect(described_class.by_time).to eq([recent, old])
    end
  end
end
