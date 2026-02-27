# frozen_string_literal: true

module Sync
  class MeetingsSync
    def initialize(client: OpenF1Client.new)
      @client = client
    end

    def call(year:)
      season = Season.find_or_create_by!(year: year)
      meetings = @client.meetings(year: year)

      meetings.each do |meeting|
        circuit = find_or_create_circuit(meeting)
        find_or_update_race(meeting, season, circuit)
      end

      season
    end

    private

    def find_or_create_circuit(meeting)
      Circuit.find_or_create_by!(api_key: meeting['circuit_key']) do |c|
        c.name = meeting['location']
        c.short_name = meeting['circuit_short_name']
        c.country = meeting['country_name']
      end
    end

    def find_or_update_race(meeting, season, circuit)
      race = Race.find_or_initialize_by(api_meeting_key: meeting['meeting_key'])
      race.assign_attributes(
        name: meeting['meeting_name'],
        official_name: meeting['meeting_official_name'],
        start_date: meeting['date_start']&.to_date,
        end_date: meeting['date_end']&.to_date,
        season: season,
        circuit: circuit
      )
      race.save!
      race
    end
  end
end
