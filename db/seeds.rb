# frozen_string_literal: true

# Sync current season meetings and sessions from OpenF1 API
year = Time.current.year
Rails.logger.debug { "Seeding F1 data for #{year}..." }

begin
  Sync::MeetingsSync.new.call(year: year)

  Season.find_by(year: year)&.races&.find_each do |race|
    Sync::SessionsSync.new.call(race: race)
  end

  # Sync drivers from the latest session that has data
  latest_session = Session.order(start_date: :desc).first
  Sync::DriversSync.new.call(session_key: latest_session.api_session_key) if latest_session

  Rails.logger.debug { "Seeded: #{Race.count} races, #{Session.count} sessions, #{Driver.count} drivers" }
rescue OpenF1Client::ApiError => e
  Rails.logger.debug { "Warning: Could not seed from API (#{e.message}). Skipping live data sync." }
end
