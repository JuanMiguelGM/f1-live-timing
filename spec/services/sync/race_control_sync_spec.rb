# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Sync::RaceControlSync do
  let(:client) { instance_double(OpenF1Client) }
  let(:service) { described_class.new(client: client) }
  let(:session) { create(:session) }

  let(:api_message) do
    {
      'date' => '2024-03-01T16:00:00+00:00',
      'category' => 'Flag',
      'flag' => 'GREEN',
      'scope' => 'Track',
      'sector' => nil,
      'message' => 'GREEN LIGHT - PIT EXIT OPEN',
      'driver_number' => nil,
      'lap_number' => nil
    }
  end

  it 'creates race control messages from API data' do
    allow(client).to receive(:race_control).and_return([api_message])

    expect { service.call(session: session) }.to change(RaceControlMessage, :count).by(1)

    msg = RaceControlMessage.last
    expect(msg.category).to eq('Flag')
    expect(msg.flag).to eq('GREEN')
    expect(msg.message).to eq('GREEN LIGHT - PIT EXIT OPEN')
  end

  it 'does not duplicate messages already synced' do
    create(:race_control_message, session: session,
                                  recorded_at: Time.zone.parse('2024-03-01T16:00:00+00:00'))

    allow(client).to receive(:race_control).and_return([api_message])

    expect { service.call(session: session) }.not_to change(RaceControlMessage, :count)
  end
end
