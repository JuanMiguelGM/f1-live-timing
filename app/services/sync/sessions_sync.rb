# frozen_string_literal: true

module Sync
  class SessionsSync
    def initialize(client: OpenF1Client.new)
      @client = client
    end

    def call(race:)
      api_sessions = @client.sessions(meeting_key: race.api_meeting_key)

      api_sessions.map do |api_session|
        session = Session.find_or_initialize_by(api_session_key: api_session['session_key'])
        session.assign_attributes(
          session_type: api_session['session_name'],
          status: determine_status(api_session),
          start_date: api_session['date_start'],
          end_date: api_session['date_end'],
          race: race
        )
        session.save!
        session
      end
    end

    private

    def determine_status(api_session)
      start_time = Time.zone.parse(api_session['date_start'])
      end_time = Time.zone.parse(api_session['date_end'])
      now = Time.current

      if now < start_time
        'upcoming'
      elsif now > end_time
        'finished'
      else
        'live'
      end
    end
  end
end
