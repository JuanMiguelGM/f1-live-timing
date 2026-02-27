# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Sync::WeatherSync do
  let(:client) { instance_double(OpenF1Client) }
  let(:service) { described_class.new(client: client) }
  let(:session) { create(:session) }

  let(:api_weather) do
    {
      'date' => '2024-03-01T16:00:00+00:00',
      'air_temperature' => 25.5,
      'track_temperature' => 42.0,
      'humidity' => 55.0,
      'pressure' => 1013.0,
      'wind_speed' => 3.2,
      'wind_direction' => 180,
      'rainfall' => 0
    }
  end

  it 'creates a weather snapshot from API data' do
    allow(client).to receive(:weather).and_return([api_weather])

    expect { service.call(session: session) }.to change(WeatherSnapshot, :count).by(1)

    snapshot = WeatherSnapshot.last
    expect(snapshot.air_temperature).to eq(25.5)
    expect(snapshot.track_temperature).to eq(42.0)
  end

  it 'does not create duplicate when snapshot is not newer' do
    create(:weather_snapshot, session: session,
                              recorded_at: Time.zone.parse('2024-03-01T16:00:00+00:00'))

    old_weather = api_weather.merge('date' => '2024-03-01T15:59:00+00:00')
    allow(client).to receive(:weather).and_return([old_weather])

    expect { service.call(session: session) }.not_to change(WeatherSnapshot, :count)
  end
end
