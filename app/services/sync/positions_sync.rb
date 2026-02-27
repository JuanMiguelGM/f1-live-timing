# frozen_string_literal: true

module Sync
  class PositionsSync
    def initialize(client: OpenF1Client.new)
      @client = client
    end

    def call(session:)
      drivers = Driver.all.index_by(&:number)

      drivers.each_value do |driver|
        sync_driver_position(session, driver)
      end
    end

    private

    def sync_driver_position(session, driver)
      api_locations = @client.locations(
        session_key: session.api_session_key,
        driver_number: driver.number
      )
      return if api_locations.empty?

      latest = api_locations.last
      car_pos = CarPosition.find_or_initialize_by(session: session, driver: driver)
      car_pos.assign_attributes(x: latest['x'], y: latest['y'], z: latest['z'], recorded_at: latest['date'])
      car_pos.save!
    rescue OpenF1Client::ApiError
      # Driver may not have location data for this session
    end
  end
end
