# frozen_string_literal: true

module Sync
  class WeatherSync
    def initialize(client: OpenF1Client.new)
      @client = client
    end

    def call(session:)
      snapshots = @client.weather(session_key: session.api_session_key)
      return if snapshots.empty?

      latest = snapshots.last
      recorded_at = Time.zone.parse(latest['date'])

      existing = session.weather_snapshots.order(recorded_at: :desc).first
      return if existing && existing.recorded_at >= recorded_at

      session.weather_snapshots.create!(
        air_temperature: latest['air_temperature'],
        track_temperature: latest['track_temperature'],
        humidity: latest['humidity'],
        pressure: latest['pressure'],
        wind_speed: latest['wind_speed'],
        wind_direction: latest['wind_direction'],
        rainfall: latest['rainfall'],
        recorded_at: recorded_at
      )
    end
  end
end
