# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Api::SessionStatus' do
  describe 'GET /api/session_status' do
    it 'returns live: true when a session is live' do
      session = create(:session, status: 'live')

      get api_session_status_path
      expect(response).to have_http_status(:ok)

      json = response.parsed_body
      expect(json['live']).to be true
      expect(json['session_id']).to eq(session.id)
    end

    it 'returns live: false with next session info when no live session' do
      create(:session, status: 'upcoming', start_date: 2.days.from_now, session_type: 'Race')

      get api_session_status_path
      expect(response).to have_http_status(:ok)

      json = response.parsed_body
      expect(json['live']).to be false
      expect(json['next_session_type']).to eq('Race')
    end

    it 'returns live: false with no next session when nothing scheduled' do
      get api_session_status_path
      expect(response).to have_http_status(:ok)

      json = response.parsed_body
      expect(json['live']).to be false
      expect(json['next_session_id']).to be_nil
    end
  end
end
