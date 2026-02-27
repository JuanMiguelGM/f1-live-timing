# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Sync::SessionsSync do
  let(:client) { instance_double(OpenF1Client) }
  let(:sync) { described_class.new(client: client) }
  let(:race) { create(:race, api_meeting_key: 1229) }

  let(:session_data) do
    [
      {
        'session_key' => 9465,
        'session_name' => 'Practice 1',
        'date_start' => 1.week.ago.iso8601,
        'date_end' => (1.week.ago + 1.hour).iso8601
      }
    ]
  end

  describe '#call' do
    before do
      allow(client).to receive(:sessions).with(meeting_key: 1229).and_return(session_data)
    end

    it 'creates sessions for the race' do
      expect { sync.call(race: race) }.to change(Session, :count).by(1)
      session = Session.last
      expect(session.api_session_key).to eq(9465)
      expect(session.session_type).to eq('Practice 1')
      expect(session.status).to eq('finished')
    end

    it 'is idempotent' do
      sync.call(race: race)
      expect { sync.call(race: race) }.not_to change(Session, :count)
    end
  end
end
