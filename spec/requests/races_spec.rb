# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Races' do
  describe 'GET /races' do
    it 'renders the calendar page' do
      season = create(:season, year: Time.current.year)
      race = create(:race, season: season)

      get races_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include(race.name)
    end

    it 'renders empty state with no data' do
      get races_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include('No race data')
    end
  end

  describe 'GET /races/:id' do
    it 'renders the race detail page' do
      race = create(:race)
      session = create(:session, race: race)

      get race_path(race)
      expect(response).to have_http_status(:ok)
      expect(response.body).to include(race.name)
      expect(response.body).to include(session.session_type)
    end
  end
end
