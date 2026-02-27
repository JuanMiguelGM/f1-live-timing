# frozen_string_literal: true

require 'rails_helper'

RSpec.describe SessionLifecycleManager do
  let(:client) { instance_double(OpenF1Client) }
  let(:manager) { described_class.new(client: client) }

  before do
    allow(client).to receive_messages(
      positions: [], laps: [], stints: [], locations: [],
      race_control: [], weather: [], team_radio: []
    )
  end

  describe '#active_pollers' do
    it 'starts a poller when a session goes live' do
      session = create(:session, status: 'live')

      manager.send(:manage_pollers)

      expect(manager.active_pollers).to have_key(session.id)
      expect(manager.active_pollers[session.id]).to be_running

      # Cleanup
      manager.active_pollers.each_value(&:stop)
    end

    it 'stops a poller when a session is no longer live' do
      session = create(:session, status: 'live')

      manager.send(:manage_pollers)
      expect(manager.active_pollers).to have_key(session.id)

      session.update!(status: 'finished')
      manager.send(:manage_pollers)

      expect(manager.active_pollers).to be_empty
    end
  end

  describe '#stop' do
    it 'shuts down all pollers' do
      create(:session, status: 'live')

      manager.send(:manage_pollers)
      manager.stop

      expect(manager.active_pollers).to be_empty
    end
  end
end
