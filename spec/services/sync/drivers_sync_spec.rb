# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Sync::DriversSync do
  let(:client) { instance_double(OpenF1Client) }
  let(:sync) { described_class.new(client: client) }

  let(:driver_data) do
    [
      {
        'driver_number' => 1,
        'full_name' => 'Max VERSTAPPEN',
        'name_acronym' => 'VER',
        'team_name' => 'Red Bull Racing',
        'team_colour' => '3671c6',
        'headshot_url' => 'https://example.com/ver.png'
      },
      {
        'driver_number' => 44,
        'full_name' => 'Lewis HAMILTON',
        'name_acronym' => 'HAM',
        'team_name' => 'Ferrari',
        'team_colour' => 'e8002d',
        'headshot_url' => 'https://example.com/ham.png'
      }
    ]
  end

  describe '#call' do
    before do
      allow(client).to receive(:drivers).with(session_key: 9468).and_return(driver_data)
    end

    it 'creates teams and drivers' do
      expect { sync.call(session_key: 9468) }
        .to change(Team, :count).by(2)
        .and change(Driver, :count).by(2)
    end

    it 'sets correct driver attributes' do
      sync.call(session_key: 9468)
      driver = Driver.find_by(number: 1)
      expect(driver.full_name).to eq('Max VERSTAPPEN')
      expect(driver.name_acronym).to eq('VER')
      expect(driver.team.name).to eq('Red Bull Racing')
    end

    it 'is idempotent' do
      sync.call(session_key: 9468)
      expect { sync.call(session_key: 9468) }.not_to change(Driver, :count)
    end
  end
end
