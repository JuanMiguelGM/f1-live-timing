# frozen_string_literal: true

module RaceHelper
  def race_time_status(race)
    if race.sessions.live.any?
      :live
    elsif race.start_date && race.start_date > Time.current
      :upcoming
    else
      :past
    end
  end

  def race_winner(race)
    race_session = race.sessions.find { |s| s.session_type == 'Race' && s.status == 'finished' }
    return nil unless race_session

    race_session.timing_entries.min_by { |e| e.position || Float::INFINITY }
  end
end
