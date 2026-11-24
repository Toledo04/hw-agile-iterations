# frozen_string_literal: true

require 'faraday'

# A small wrapper around the Currents news API (https://currentsapi.services/en/docs/).
# Iteration 2 extra credit: an alternative to the News API that the free plan
# allows on a deployed app. Get a free key and save it as CURRENTS_API_KEY.
#
#   client = Currents::Client.from_credentials
#   client.search(keywords: 'Padilla immigration', limit: 5)
#
# Call it from Rails (a controller or model), never from browser JavaScript,
# so the API key stays on the server.
module Currents
  # One search result. Use these fields to build a NewsItem.
  Article = Struct.new(:title, :url, :description, :author, :published, keyword_init: true)

  class Error < StandardError; end

  class Client
    BASE_URL = 'https://api.currentsapi.services/v1/'

    def self.from_credentials
      new(ENV.fetch('CURRENTS_API_KEY', Rails.application.credentials.currents_api_key))
    end

    def initialize(api_key)
      raise ArgumentError, 'Missing CURRENTS_API_KEY' if api_key.blank?

      @conn = Faraday.new(url: BASE_URL, headers: { 'Authorization' => "Bearer #{api_key}" }) do |f|
        f.response :json
        f.options.timeout = 10
      end
    end

    # GET /v1/search. When `keywords` has several words, Currents only returns
    # articles that contain every word, so keep searches short.
    def search(keywords:, language: 'en', limit: 5)
      response = @conn.get('search', keywords: keywords, language: language, page_size: limit)
      news = response.body.is_a?(Hash) ? Array(response.body['news']) : []

      # TODO: Right now this returns the raw Hashes parsed from the JSON, and
      # errors are silently ignored. Finish this method so that it:
      #   * raises Currents::Error when the status is not 200
      #     (401: bad API key, 429: the free plan's daily limit was reached);
      #   * returns Currents::Article objects instead of Hashes;
      #   * raises Currents::Error when Currents cannot be reached (Faraday::Error).
      news.first(limit)
    end
  end
end
