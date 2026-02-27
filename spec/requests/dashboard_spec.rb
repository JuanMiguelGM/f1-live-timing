# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Dashboard' do
  describe 'GET /' do
    it 'renders successfully with no data' do
      get root_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include('No Session Data')
    end

    context 'when a live session exists' do
      it 'renders the timing tower' do
        session = create(:session, status: 'live')
        driver = create(:driver)
        create(:timing_entry, session: session, driver: driver, position: 1)

        get root_path
        expect(response).to have_http_status(:ok)
        expect(response.body).to include(driver.name_acronym)
        expect(response.body).to include('data-controller="timing-tower track-map live-session"')
      end
    end

    context 'when no live session exists' do
      it 'shows last session results' do
        session = create(:session, status: 'finished')
        driver = create(:driver)
        create(:timing_entry, session: session, driver: driver, position: 1)

        get root_path
        expect(response).to have_http_status(:ok)
        expect(response.body).to include('Last Session')
        expect(response.body).to include(driver.name_acronym)
      end

      it 'shows countdown to next session' do
        create(:session, status: 'upcoming', start_date: 2.days.from_now)

        get root_path
        expect(response).to have_http_status(:ok)
        expect(response.body).to include('Next Session')
        expect(response.body).to include('data-controller="countdown session-poll"')
      end
    end
  end
end
