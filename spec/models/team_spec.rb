# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Team do
  subject(:team) { build(:team) }

  describe 'validations' do
    it { is_expected.to be_valid }

    it 'requires a name' do
      team.name = nil
      expect(team).not_to be_valid
    end

    it 'requires a unique name' do
      create(:team, name: 'Red Bull Racing')
      team.name = 'Red Bull Racing'
      expect(team).not_to be_valid
    end

    it 'requires a colour' do
      team.colour = nil
      expect(team).not_to be_valid
    end
  end

  describe 'associations' do
    it 'has many drivers' do
      team = create(:team)
      create(:driver, team: team)
      expect(team.drivers.count).to eq(1)
    end
  end
end
