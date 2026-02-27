# frozen_string_literal: true

require 'rails_helper'

RSpec.describe OpenF1Client do
  subject(:client) { described_class.new }

  describe '#meetings' do
    it 'fetches meetings for a given year' do
      stub_request(:get, 'https://api.openf1.org/v1/meetings?year=2024')
        .to_return(status: 200, body: [{ 'meeting_key' => 1229 }].to_json)

      result = client.meetings(year: 2024)
      expect(result).to eq([{ 'meeting_key' => 1229 }])
    end

    it 'raises ApiError on non-200 responses' do
      stub_request(:get, 'https://api.openf1.org/v1/meetings?year=2024')
        .to_return(status: 500, body: 'Server Error')

      expect { client.meetings(year: 2024) }.to raise_error(described_class::ApiError)
    end
  end

  describe '#drivers' do
    it 'fetches drivers for a given session' do
      stub_request(:get, 'https://api.openf1.org/v1/drivers?session_key=9468')
        .to_return(status: 200, body: [{ 'driver_number' => 1 }].to_json)

      result = client.drivers(session_key: 9468)
      expect(result).to eq([{ 'driver_number' => 1 }])
    end
  end
end
