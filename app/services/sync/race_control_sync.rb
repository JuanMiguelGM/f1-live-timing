# frozen_string_literal: true

module Sync
  class RaceControlSync
    def initialize(client: OpenF1Client.new)
      @client = client
    end

    def call(session:)
      messages = @client.race_control(session_key: session.api_session_key)
      latest_recorded = session.race_control_messages.maximum(:recorded_at)

      messages.each do |msg|
        recorded_at = Time.zone.parse(msg['date'])
        next if latest_recorded && recorded_at <= latest_recorded

        session.race_control_messages.create!(
          category: msg['category'],
          flag: msg['flag'],
          scope: msg['scope'],
          sector: msg['sector'],
          message: msg['message'],
          driver_number: msg['driver_number'],
          lap_number: msg['lap_number'],
          recorded_at: recorded_at
        )
      end
    end
  end
end
