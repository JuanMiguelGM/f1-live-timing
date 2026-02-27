# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Calendar', type: :system do
  let(:season) { create(:season, year: Time.current.year) }
  let(:circuit) { create(:circuit, name: 'Silverstone', country: 'United Kingdom') }
  let(:race) { create(:race, name: 'British Grand Prix', season: season, circuit: circuit) }

  before do
    driven_by(:rack_test)
    create(:session, race: race, session_type: 'Race', status: 'finished')
  end

  it 'shows the race calendar with races' do
    visit races_path

    expect(page).to have_text('British Grand Prix')
    expect(page).to have_text('United Kingdom')
  end

  it 'navigates to race detail page' do
    visit race_path(race)

    expect(page).to have_text('British Grand Prix')
    expect(page).to have_text('Silverstone')
    expect(page).to have_text('Race')
  end

  it 'links back to calendar from race detail' do
    visit race_path(race)

    click_link 'Calendar'

    expect(page).to have_current_path(races_path)
  end
end
