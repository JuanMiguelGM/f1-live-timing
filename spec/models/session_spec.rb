# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Session do
  subject(:session) { build(:session) }

  describe 'validations' do
    it { is_expected.to be_valid }

    it 'requires an api_session_key' do
      session.api_session_key = nil
      expect(session).not_to be_valid
    end

    it 'requires a unique api_session_key' do
      create(:session, api_session_key: 9999)
      session.api_session_key = 9999
      expect(session).not_to be_valid
    end

    it 'requires a session_type' do
      session.session_type = nil
      expect(session).not_to be_valid
    end
  end

  describe 'scopes' do
    it '.live returns sessions with live status' do
      live = create(:session, status: 'live')
      create(:session, status: 'finished')
      expect(described_class.live).to eq([live])
    end

    it '.finished returns sessions with finished status' do
      create(:session, status: 'live')
      finished = create(:session, status: 'finished')
      expect(described_class.finished).to eq([finished])
    end

    it '.by_date orders by start_date descending' do
      old = create(:session, start_date: 1.week.ago)
      recent = create(:session, start_date: 1.hour.ago)
      expect(described_class.by_date).to eq([recent, old])
    end
  end
end
