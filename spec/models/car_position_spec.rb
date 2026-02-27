# frozen_string_literal: true

require 'rails_helper'

RSpec.describe CarPosition do
  subject(:car_position) { build(:car_position) }

  describe 'validations' do
    it { is_expected.to be_valid }

    it 'requires x' do
      car_position.x = nil
      expect(car_position).not_to be_valid
    end

    it 'requires y' do
      car_position.y = nil
      expect(car_position).not_to be_valid
    end

    it 'enforces unique driver per session' do
      existing = create(:car_position)
      car_position.session = existing.session
      car_position.driver = existing.driver
      expect(car_position).not_to be_valid
    end
  end
end
