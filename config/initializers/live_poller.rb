# frozen_string_literal: true

# Start the session lifecycle manager in a background thread on server boot.
# This auto-detects live F1 sessions and starts/stops pollers accordingly.
#
# Only runs in the server process (not in rake tasks, console, or tests).

Rails.application.config.after_initialize do
  if defined?(Rails::Server) && !Rails.env.test?
    Thread.new do
      sleep 5 # Let the server finish booting
      Rails.logger.info '[LivePoller] Initializing session lifecycle manager'
      manager = SessionLifecycleManager.new
      manager.start

      at_exit do
        Rails.logger.info '[LivePoller] Shutting down session lifecycle manager'
        manager.stop
      end
    end
  end
end
