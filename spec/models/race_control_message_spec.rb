# frozen_string_literal: true

require 'rails_helper'

RSpec.describe RaceControlMessage do
  subject(:msg) { build(:race_control_message) }

  describe 'validations' do
    it { is_expected.to be_valid }

    it 'requires a message' do
      msg.message = nil
      expect(msg).not_to be_valid
    end

    it 'requires recorded_at' do
      msg.recorded_at = nil
      expect(msg).not_to be_valid
    end
  end

  describe 'associations' do
    it 'belongs to a session' do
      expect(msg.session).to be_a(Session)
    end
  end

  describe 'scopes' do
    it 'orders by time descending' do
      session = create(:session)
      old = create(:race_control_message, session: session, recorded_at: 1.hour.ago)
      recent = create(:race_control_message, session: session, recorded_at: Time.current)

      expect(described_class.by_time).to eq([recent, old])
    end

    it 'filters flags only' do
      session = create(:session)
      flag = create(:race_control_message, session: session, category: 'Flag')
      create(:race_control_message, session: session, category: 'Other')

      expect(described_class.flags_only).to eq([flag])
    end
  end
end
