# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Sync::TeamRadioSync do
  let(:client) { instance_double(OpenF1Client) }
  let(:service) { described_class.new(client: client) }
  let(:session) { create(:session) }
  let(:driver) { create(:driver, number: 55) }

  let(:api_radio) do
    {
      'date' => '2024-03-01T16:00:00+00:00',
      'driver_number' => 55,
      'recording_url' => 'https://livetiming.formula1.com/static/2024/TeamRadio/driver_55.mp3'
    }
  end

  before { driver }

  it 'creates team radio entries from API data' do
    allow(client).to receive(:team_radio).and_return([api_radio])

    expect { service.call(session: session) }.to change(TeamRadio, :count).by(1)

    radio = TeamRadio.last
    expect(radio.driver).to eq(driver)
    expect(radio.recording_url).to include('driver_55.mp3')
  end

  it 'skips entries for unknown drivers' do
    unknown_radio = api_radio.merge('driver_number' => 999)
    allow(client).to receive(:team_radio).and_return([unknown_radio])

    expect { service.call(session: session) }.not_to change(TeamRadio, :count)
  end
end
