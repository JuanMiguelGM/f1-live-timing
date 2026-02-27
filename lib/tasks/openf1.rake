# frozen_string_literal: true

namespace :openf1 do
  desc 'Sync all meetings (races) for a given year from OpenF1 API'
  task :sync_season, [:year] => :environment do |_t, args|
    year = (args[:year] || Time.current.year).to_i
    puts "Syncing season #{year}..."

    season = Sync::MeetingsSync.new.call(year: year)
    puts "  Created/updated #{season.races.count} races"

    season.races.find_each do |race|
      puts "  Syncing sessions for #{race.name}..."
      sessions = Sync::SessionsSync.new.call(race: race)
      puts "    #{sessions.size} sessions synced"
    end

    puts "Done! Season #{year} synced."
  end

  desc 'Sync drivers for a given session key from OpenF1 API'
  task :sync_drivers, [:session_key] => :environment do |_t, args|
    session_key = args[:session_key].to_i
    puts "Syncing drivers for session #{session_key}..."
    Sync::DriversSync.new.call(session_key: session_key)
    puts "Done! #{Driver.count} drivers in database."
  end

  desc 'Sync timing data for a given session'
  task :sync_timing, [:session_key] => :environment do |_t, args|
    session = Session.find_by!(api_session_key: args[:session_key].to_i)
    puts "Syncing timing for #{session.session_type} (#{session.race.name})..."
    Sync::TimingSync.new.call(session: session)
    puts "Done! #{session.timing_entries.count} timing entries."
  end

  desc 'Sync car positions for a given session'
  task :sync_positions, [:session_key] => :environment do |_t, args|
    session = Session.find_by!(api_session_key: args[:session_key].to_i)
    puts "Syncing positions for #{session.session_type} (#{session.race.name})..."
    Sync::PositionsSync.new.call(session: session)
    puts "Done! #{session.car_positions.count} car positions."
  end
end
