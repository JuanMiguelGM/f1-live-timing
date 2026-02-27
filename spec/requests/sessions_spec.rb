# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Sessions' do
  let!(:session) { create(:session) }
  let!(:driver) { create(:driver) }

  before { create(:timing_entry, session: session, driver: driver, position: 1) }

  describe 'GET /sessions/:id' do
    it 'renders the session page' do
      get session_path(session)
      expect(response).to have_http_status(:ok)
      expect(response.body).to include(driver.name_acronym)
    end
  end

  describe 'GET /sessions/:id/timing_data' do
    it 'returns timing data as JSON' do
      get timing_data_session_path(session)
      expect(response).to have_http_status(:ok)

      json = response.parsed_body
      expect(json.size).to eq(1)
      expect(json.first['driver_acronym']).to eq(driver.name_acronym)
      expect(json.first['position']).to eq(1)
    end
  end

  describe 'GET /sessions/:id/positions' do
    it 'returns car positions as JSON' do
      create(:car_position, session: session, driver: driver, x: 100.0, y: 200.0)

      get positions_session_path(session)
      expect(response).to have_http_status(:ok)

      json = response.parsed_body
      expect(json.size).to eq(1)
      expect(json.first['x']).to eq(100.0)
    end
  end
end
