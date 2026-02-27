# frozen_string_literal: true

require 'rails_helper'

RSpec.describe RaceHelper do
  describe '#race_time_status' do
    it 'returns :live when a session is live' do
      race = create(:race)
      create(:session, race: race, status: 'live')

      expect(helper.race_time_status(race)).to eq(:live)
    end

    it 'returns :past when race end date is in the past' do
      race = create(:race, end_date: 1.week.ago)

      expect(helper.race_time_status(race)).to eq(:past)
    end

    it 'returns :upcoming when race start date is in the future' do
      race = create(:race, start_date: 1.week.from_now, end_date: 2.weeks.from_now)

      expect(helper.race_time_status(race)).to eq(:upcoming)
    end
  end

  describe '#race_winner' do
    it 'returns the P1 entry from the finished Race session' do
      race = create(:race)
      session = create(:session, race: race, session_type: 'Race', status: 'finished')
      driver = create(:driver)
      entry = create(:timing_entry, session: session, driver: driver, position: 1)

      expect(helper.race_winner(race).id).to eq(entry.id)
    end

    it 'returns nil when no finished Race session exists' do
      race = create(:race)
      create(:session, race: race, session_type: 'Practice 1', status: 'finished')

      expect(helper.race_winner(race)).to be_nil
    end
  end
end
