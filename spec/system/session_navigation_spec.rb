# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Session navigation', type: :system do
  let(:team) { create(:team, name: 'McLaren', colour: 'FF8000') }
  let(:driver) { create(:driver, full_name: 'Lando Norris', name_acronym: 'NOR', number: 4, team: team) }
  let(:session) { create(:session, status: 'finished', session_type: 'Race') }

  before do
    driven_by(:rack_test)
    create(:timing_entry, session: session, driver: driver, position: 1)
  end

  it 'shows session detail page with timing data' do
    visit session_path(session)

    expect(page).to have_text('NOR')
    expect(page).to have_text('Race')
  end

  it 'provides JSON timing data endpoint' do
    visit timing_data_session_path(session, format: :json)

    expect(page).to have_text('NOR')
  end
end
