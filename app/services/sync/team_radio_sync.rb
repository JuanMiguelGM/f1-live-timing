# frozen_string_literal: true

module Sync
  class TeamRadioSync
    def initialize(client: OpenF1Client.new)
      @client = client
    end

    def call(session:)
      drivers = Driver.all.index_by(&:number)
      radios = @client.team_radio(session_key: session.api_session_key)
      latest_recorded = session.team_radios.maximum(:recorded_at)

      radios.each do |radio|
        recorded_at = Time.zone.parse(radio['date'])
        next if latest_recorded && recorded_at <= latest_recorded

        driver = drivers[radio['driver_number']]
        next unless driver

        session.team_radios.create!(
          driver: driver,
          recording_url: radio['recording_url'],
          recorded_at: recorded_at
        )
      end
    end
  end
end
