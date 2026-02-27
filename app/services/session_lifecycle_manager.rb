# frozen_string_literal: true

require 'concurrent'

class SessionLifecycleManager
  CHECK_INTERVAL = 60 # seconds between session status checks
  LOG_TAG = '[SessionLifecycleManager]'

  def initialize(client: OpenF1Client.new)
    @client = client
    @pollers = {}
    @mutex = Mutex.new
    @task = nil
  end

  def start
    Rails.logger.info "#{LOG_TAG} Starting lifecycle manager"

    # Check immediately on start
    check_sessions

    @task = Concurrent::TimerTask.new(execution_interval: CHECK_INTERVAL) do
      check_sessions
    end
    @task.execute
  end

  def stop
    Rails.logger.info "#{LOG_TAG} Stopping lifecycle manager"
    @task&.shutdown

    @mutex.synchronize do
      @pollers.each_value(&:stop)
      @pollers.clear
    end
  end

  def active_pollers
    @mutex.synchronize { @pollers.dup }
  end

  private

  def check_sessions
    sync_session_statuses
    manage_pollers
  rescue StandardError => e
    Rails.logger.error "#{LOG_TAG} Error checking sessions: #{e.message}"
  end

  def sync_session_statuses
    live_sessions = Session.live
    return if live_sessions.any?

    # If no sessions are currently live, check API for newly started sessions
    recent_races = Race.order(start_date: :desc).limit(3)
    recent_races.each do |race|
      Sync::SessionsSync.new(client: @client).call(race: race)
    end
  rescue OpenF1Client::ApiError => e
    Rails.logger.warn "#{LOG_TAG} API error syncing session statuses: #{e.message}"
  end

  def manage_pollers
    live_sessions = Session.live.to_a
    live_ids = live_sessions.to_set(&:id)

    @mutex.synchronize do
      # Stop pollers for sessions that are no longer live
      @pollers.each do |session_id, poller|
        next if live_ids.include?(session_id)

        Rails.logger.info "#{LOG_TAG} Session #{session_id} no longer live, stopping poller"
        poller.stop
        @pollers.delete(session_id)
      end

      # Start pollers for newly live sessions
      live_sessions.each do |session|
        next if @pollers.key?(session.id)

        Rails.logger.info "#{LOG_TAG} Session #{session.id} is live, starting poller"
        poller = LiveSessionPoller.new(session, client: @client)
        poller.start
        @pollers[session.id] = poller
      end
    end
  end
end
