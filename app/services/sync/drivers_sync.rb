# frozen_string_literal: true

module Sync
  class DriversSync
    def initialize(client: OpenF1Client.new)
      @client = client
    end

    def call(session_key:)
      api_drivers = @client.drivers(session_key: session_key)

      api_drivers.each do |api_driver|
        team = find_or_update_team(api_driver)
        find_or_update_driver(api_driver, team)
      end
    end

    private

    def find_or_update_team(api_driver)
      team = Team.find_or_initialize_by(name: api_driver['team_name'])
      team.colour = api_driver['team_colour'] if api_driver['team_colour']
      team.save!
      team
    end

    def find_or_update_driver(api_driver, team)
      driver = Driver.find_or_initialize_by(number: api_driver['driver_number'])
      driver.assign_attributes(
        full_name: api_driver['full_name'],
        name_acronym: api_driver['name_acronym'],
        headshot_url: api_driver['headshot_url'],
        team: team
      )
      driver.save!
      driver
    end
  end
end
