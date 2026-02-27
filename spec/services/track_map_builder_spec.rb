# frozen_string_literal: true

require 'rails_helper'

RSpec.describe TrackMapBuilder do
  let(:client) { instance_double(OpenF1Client) }
  let(:builder) { described_class.new(client: client) }
  let(:session) { create(:session) }

  describe '#call' do
    context 'when circuit already has track data' do
      it 'returns the circuit without fetching' do
        session.race.circuit.update!(track_coordinates_json: '[{"x":1,"y":2}]', svg_data: 'M 1,2')

        result = builder.call(session: session)
        expect(result.track_coordinates_json).to be_present
      end
    end

    context 'when no drivers exist' do
      it 'returns the circuit without fetching' do
        result = builder.call(session: session)
        expect(result.track_coordinates_json).to be_blank
      end
    end

    context 'when location data is available' do
      it 'generates SVG and stores coordinates' do
        create(:driver)

        locations = (1..50).map do |i|
          { 'x' => i * 100.0, 'y' => (i * 50.0) + (Math.sin(i) * 200), 'date' => Time.current.iso8601 }
        end

        allow(client).to receive(:locations).and_return(locations)

        result = builder.call(session: session)
        expect(result.svg_data).to start_with('M ')
        expect(result.track_coordinates_json).to be_present
      end
    end
  end
end
