# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Sync::MeetingsSync do
  let(:client) { instance_double(OpenF1Client) }
  let(:sync) { described_class.new(client: client) }

  let(:meeting_data) do
    [
      {
        'meeting_key' => 1229,
        'meeting_name' => 'Bahrain Grand Prix',
        'meeting_official_name' => 'FORMULA 1 GULF AIR BAHRAIN GRAND PRIX 2024',
        'circuit_key' => 63,
        'location' => 'Sakhir',
        'circuit_short_name' => 'Sakhir',
        'country_name' => 'Bahrain',
        'date_start' => '2024-02-29T11:30:00+00:00',
        'date_end' => '2024-03-02T17:00:00+00:00'
      }
    ]
  end

  describe '#call' do
    before do
      allow(client).to receive(:meetings).with(year: 2024).and_return(meeting_data)
    end

    it 'creates a season' do
      expect { sync.call(year: 2024) }.to change(Season, :count).by(1)
      expect(Season.last.year).to eq(2024)
    end

    it 'creates a circuit' do
      expect { sync.call(year: 2024) }.to change(Circuit, :count).by(1)
      circuit = Circuit.last
      expect(circuit.api_key).to eq(63)
      expect(circuit.name).to eq('Sakhir')
    end

    it 'creates a race' do
      expect { sync.call(year: 2024) }.to change(Race, :count).by(1)
      race = Race.last
      expect(race.api_meeting_key).to eq(1229)
      expect(race.name).to eq('Bahrain Grand Prix')
    end

    it 'is idempotent' do
      sync.call(year: 2024)
      expect { sync.call(year: 2024) }.not_to change(Race, :count)
    end
  end
end
