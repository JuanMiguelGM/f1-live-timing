# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Driver do
  subject(:driver) { build(:driver) }

  describe 'validations' do
    it { is_expected.to be_valid }

    it 'requires a number' do
      driver.number = nil
      expect(driver).not_to be_valid
    end

    it 'requires a full_name' do
      driver.full_name = nil
      expect(driver).not_to be_valid
    end

    it 'requires a name_acronym' do
      driver.name_acronym = nil
      expect(driver).not_to be_valid
    end
  end

  describe 'associations' do
    it 'belongs to a team' do
      expect(driver.team).to be_present
    end
  end
end
