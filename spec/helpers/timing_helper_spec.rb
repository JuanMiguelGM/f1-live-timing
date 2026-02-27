# frozen_string_literal: true

require 'rails_helper'

RSpec.describe TimingHelper do
  describe '#format_gap' do
    it 'returns LEADER for zero gap' do
      expect(helper.format_gap('0.000')).to eq('LEADER')
    end

    it 'prepends + to positive gaps' do
      expect(helper.format_gap('1.234')).to eq('+1.234')
    end

    it 'does not double-prepend +' do
      expect(helper.format_gap('+1.234')).to eq('+1.234')
    end

    it 'returns empty string for blank' do
      expect(helper.format_gap(nil)).to eq('')
    end
  end

  describe '#sector_color_class' do
    let(:entry) { build(:timing_entry) }

    it 'returns purple for session best' do
      entry.sector_1_sb = true
      expect(helper.sector_color_class(entry, 1)).to include('purple')
    end

    it 'returns green for personal best' do
      entry.sector_1_pb = true
      entry.sector_1_sb = false
      expect(helper.sector_color_class(entry, 1)).to include('green')
    end

    it 'returns gray for normal' do
      entry.sector_1_pb = false
      entry.sector_1_sb = false
      expect(helper.sector_color_class(entry, 1)).to include('gray')
    end
  end

  describe '#tire_short_name' do
    it 'returns S for SOFT' do
      expect(helper.tire_short_name('SOFT')).to eq('S')
    end

    it 'returns M for MEDIUM' do
      expect(helper.tire_short_name('MEDIUM')).to eq('M')
    end

    it 'returns H for HARD' do
      expect(helper.tire_short_name('HARD')).to eq('H')
    end
  end
end
