# frozen_string_literal: true

require 'rails_helper'

RSpec.describe TrackMapBuilder do
  let(:client) { instance_double(OpenF1Client) }
  let(:builder) { described_class.new(client: client) }
  let(:session) { create(:session) }

  before do
    # Stub seed file so tests exercise API path, not seed data
    allow(described_class).to receive(:load_seed_file).and_return(nil)
  end

  describe '#call' do
    context 'when circuit already has track data' do
      it 'returns the circuit without fetching' do
        session.race.circuit.update!(track_coordinates_json: '[{"x":1,"y":2}]', svg_data: 'M 1,2')

        result = builder.call(session: session)
        expect(result.track_coordinates_json).to be_present
      end

      it 'regenerates when force is true' do
        session.race.circuit.update!(track_coordinates_json: '[{"x":1,"y":2}]', svg_data: 'M 1,2')
        create(:driver)

        locations = generate_oval_locations(200)
        allow(client).to receive(:locations).and_return(locations, [])

        result = builder.call(session: session, force: true)
        expect(result.svg_data).to include('C ')
      end
    end

    context 'when no drivers exist' do
      it 'returns the circuit without fetching' do
        result = builder.call(session: session)
        expect(result.track_coordinates_json).to be_blank
      end
    end

    context 'when location data forms a complete lap' do
      it 'generates smooth Bézier SVG path' do
        create(:driver)

        locations = generate_oval_locations(300)
        allow(client).to receive(:locations).and_return(locations, [])

        result = builder.call(session: session)
        expect(result.svg_data).to start_with('M ')
        expect(result.svg_data).to include('C ')
        expect(result.svg_data).to end_with(' Z')
        expect(result.track_coordinates_json).to be_present
      end
    end

    context 'when location data is too sparse' do
      it 'returns circuit without updating' do
        create(:driver)

        locations = (1..10).map do |i|
          { 'x' => i * 100.0, 'y' => i * 50.0, 'date' => Time.current.iso8601 }
        end
        allow(client).to receive(:locations).and_return(locations, [])

        result = builder.call(session: session)
        expect(result.svg_data).to be_blank
      end
    end

    context 'when API returns empty data' do
      it 'returns circuit without updating' do
        create(:driver)
        allow(client).to receive(:locations).and_return([])

        result = builder.call(session: session)
        expect(result.svg_data).to be_blank
      end
    end

    context 'when seed data is available' do
      it 'uses seed data instead of API' do
        seed_points = generate_oval_locations(200).map { |l| { 'x' => l['x'], 'y' => l['y'] } }
        seed_data = { session.race.circuit.api_key.to_s => { 'points' => seed_points } }
        allow(described_class).to receive(:load_seed_file).and_return(seed_data)

        result = builder.call(session: session)
        expect(result.svg_data).to include('C ')
        expect(result.track_coordinates_json).to be_present
      end
    end
  end

  describe '.rebuild_all_from_seed' do
    it 'builds track maps for circuits with seed data' do
      circuit = session.race.circuit
      seed_points = generate_oval_locations(200).map { |l| { 'x' => l['x'], 'y' => l['y'] } }
      seed_data = { circuit.api_key.to_s => { 'points' => seed_points } }
      allow(described_class).to receive(:load_seed_file).and_return(seed_data)

      statuses = []
      described_class.rebuild_all_from_seed { |status, circ, _reason| statuses << [status, circ.name] }

      expect(statuses).to include([:ok, circuit.name])
      expect(circuit.reload.svg_data).to include('C ')
    end
  end

  private

  def generate_oval_locations(count)
    (0...count).map do |i|
      angle = 2.0 * Math::PI * i / count
      {
        'x' => (4000 + (2000 * Math.cos(angle))).round(1),
        'y' => (3000 + (1000 * Math.sin(angle))).round(1),
        'date' => (Time.current + (i * 0.3)).iso8601(3)
      }
    end
  end
end
