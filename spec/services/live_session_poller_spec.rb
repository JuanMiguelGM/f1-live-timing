# frozen_string_literal: true

require 'rails_helper'

RSpec.describe LiveSessionPoller do
  let(:session) { create(:session, status: 'live') }
  let(:driver) { create(:driver) }
  let(:client) { instance_double(OpenF1Client) }
  let(:poller) { described_class.new(session, client: client) }

  before do
    create(:timing_entry, session: session, driver: driver, position: 1)
    create(:car_position, session: session, driver: driver, x: 100.0, y: 200.0)

    allow(client).to receive_messages(
      positions: [{ 'driver_number' => driver.number, 'position' => 1 }],
      laps: [],
      stints: [],
      locations: [{ 'x' => 150.0, 'y' => 250.0, 'z' => 0.0, 'date' => '2024-03-01T15:00:00Z' }],
      race_control: [],
      weather: [],
      team_radio: []
    )
  end

  describe '#start and #stop' do
    it 'tracks running state' do
      expect(poller).not_to be_running

      poller.start
      expect(poller).to be_running

      poller.stop
      expect(poller).not_to be_running
    end
  end

  describe 'polling' do
    it 'syncs all data types and broadcasts via ActionCable' do
      allow(SessionChannel).to receive(:broadcast_to)

      poller.send(:poll_and_broadcast)

      expect(SessionChannel).to have_received(:broadcast_to).with(
        session, hash_including(type: :timing_update)
      )
      expect(SessionChannel).to have_received(:broadcast_to).with(
        session, hash_including(type: :position_update)
      )
      expect(SessionChannel).to have_received(:broadcast_to).with(
        session, hash_including(type: :race_control_update)
      )
    end

    it 'handles API errors gracefully' do
      allow(client).to receive(:positions).and_raise(OpenF1Client::ApiError, 'timeout')

      expect { poller.send(:poll_and_broadcast) }.not_to raise_error
    end
  end
end
