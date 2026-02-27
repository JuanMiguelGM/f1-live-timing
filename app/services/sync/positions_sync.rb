# frozen_string_literal: true

module Sync
  class PositionsSync
    def initialize(client: OpenF1Client.new)
      @client = client
    end

    def call(session:)
      drivers = Driver.all.index_by(&:number)

      drivers.each_value do |driver|
        api_locations = @client.locations(
          session_key: session.api_session_key,
          driver_number: driver.number
        )
        next if api_locations.empty?

        latest = api_locations.last

        car_pos = CarPosition.find_or_initialize_by(session: session, driver: driver)
        car_pos.assign_attributes(
          x: latest['x'],
          y: latest['y'],
          z: latest['z'],
          recorded_at: latest['date']
        )
        car_pos.save!
      end
    end
  end
end
