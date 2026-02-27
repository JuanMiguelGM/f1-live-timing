# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Circuit do
  subject(:circuit) { build(:circuit) }

  describe 'validations' do
    it { is_expected.to be_valid }

    it 'requires a name' do
      circuit.name = nil
      expect(circuit).not_to be_valid
    end

    it 'requires an api_key' do
      circuit.api_key = nil
      expect(circuit).not_to be_valid
    end

    it 'requires a unique api_key' do
      create(:circuit, api_key: 99)
      circuit.api_key = 99
      expect(circuit).not_to be_valid
    end
  end

  describe 'associations' do
    it 'has many races' do
      circuit = create(:circuit)
      create(:race, circuit: circuit)
      expect(circuit.races.count).to eq(1)
    end
  end
end
