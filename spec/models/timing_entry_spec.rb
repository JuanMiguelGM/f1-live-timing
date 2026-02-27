# frozen_string_literal: true

require 'rails_helper'

RSpec.describe TimingEntry do
  subject(:entry) { build(:timing_entry) }

  describe 'validations' do
    it { is_expected.to be_valid }

    it 'enforces unique driver per session' do
      existing = create(:timing_entry)
      entry.session = existing.session
      entry.driver = existing.driver
      expect(entry).not_to be_valid
    end
  end

  describe 'scopes' do
    it '.by_position orders by position ascending' do
      session = create(:session)
      p2 = create(:timing_entry, session: session, position: 2)
      p1 = create(:timing_entry, session: session, position: 1)
      expect(described_class.by_position).to eq([p1, p2])
    end
  end
end
