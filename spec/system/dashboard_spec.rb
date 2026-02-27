# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Dashboard', type: :system do
  before do
    driven_by(:rack_test)
  end

  context 'with a live session' do
    let(:session) do
      create(:session, status: 'live', start_date: 1.hour.ago, end_date: nil)
    end

    let(:team) { create(:team, name: 'Red Bull', colour: '3671C6') }

    before do
      driver = create(:driver, full_name: 'Max Verstappen', name_acronym: 'VER',
                               number: 1, team: team)
      create(:timing_entry, session: session, driver: driver,
                            position: 1, gap_to_leader: '0.000',
                            last_lap_time: '1:30.123', tire_compound: 'SOFT')
    end

    it 'renders the timing tower with driver data' do
      visit root_path

      expect(page).to have_text('VER')
      expect(page).to have_text('1:30.123')
      expect(page).to have_text('SOFT'[0]) # Tire short name
    end
  end

  context 'with no live session' do
    it 'renders the off-session view' do
      visit root_path

      expect(page).to have_text('F1 LIVE TIMING')
    end

    it 'shows countdown when there is an upcoming session' do
      create(:session, status: 'upcoming', start_date: 1.day.from_now, end_date: 2.days.from_now)

      visit root_path

      expect(page).to have_text('Next Session')
    end

    it 'shows last results when there is a finished session' do
      session = create(:session, status: 'finished')
      team = create(:team, name: 'Ferrari', colour: 'E8002D')
      driver = create(:driver, full_name: 'Charles Leclerc', name_acronym: 'LEC',
                               number: 16, team: team)
      create(:timing_entry, session: session, driver: driver, position: 1)

      visit root_path

      expect(page).to have_text('Last Session')
      expect(page).to have_text('LEC')
    end
  end
end
