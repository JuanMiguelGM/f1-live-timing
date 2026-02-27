# frozen_string_literal: true

require 'net/http'
require 'json'

class OpenF1Client
  BASE_URL = 'https://api.openf1.org/v1'

  class ApiError < StandardError; end

  def meetings(year:)
    get('/meetings', year: year)
  end

  def sessions(meeting_key:)
    get('/sessions', meeting_key: meeting_key)
  end

  def drivers(session_key:)
    get('/drivers', session_key: session_key)
  end

  def laps(session_key:, driver_number: nil)
    params = { session_key: session_key }
    params[:driver_number] = driver_number if driver_number
    get('/laps', **params)
  end

  def stints(session_key:, driver_number: nil)
    params = { session_key: session_key }
    params[:driver_number] = driver_number if driver_number
    get('/stints', **params)
  end

  def positions(session_key:, driver_number: nil)
    params = { session_key: session_key }
    params[:driver_number] = driver_number if driver_number
    get('/position', **params)
  end

  def locations(session_key:, driver_number: nil, **filters)
    params = { session_key: session_key }
    params[:driver_number] = driver_number if driver_number
    params.merge!(filters)
    get('/location', **params)
  end

  def race_control(session_key:)
    get('/race_control', session_key: session_key)
  end

  def weather(session_key:)
    get('/weather', session_key: session_key)
  end

  def team_radio(session_key:)
    get('/team_radio', session_key: session_key)
  end

  private

  def get(path, **params)
    uri = URI("#{BASE_URL}#{path}")
    uri.query = URI.encode_www_form(params) unless params.empty?

    retries = 0
    loop do
      response = Net::HTTP.get_response(uri)

      if response.code == '429' && retries < 5
        retries += 1
        sleep(3 * retries)
        next
      end

      raise ApiError, "OpenF1 API error: #{response.code} for #{path}" unless response.is_a?(Net::HTTPSuccess)

      return JSON.parse(response.body)
    end
  end
end
