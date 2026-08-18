module Billetto
  class Client
    def initialize(
      api_key: ENV.fetch("BILLETTO_API_KEY"),
      api_secret: ENV["BILLETTO_API_SECRET"]
    )
      @api_key = api_key
      @api_secret = api_secret
    end

    def get(path, params: {})
      response = connection.get(path) do |request|
        request.params.update(params)
      end

      handle_response(response)
    rescue Faraday::TimeoutError, Faraday::ConnectionFailed => e
      Rails.logger.error(
        "Billetto API connection error: #{e.class}: #{e.message}"
      )

      raise Billetto::ApiError, "Unable to connect to Billetto API"
    end

    private

    def connection
      Faraday.new(url: base_url) do |faraday|
        faraday.request :json

        faraday.request :retry,
          max: 2,
          interval: 0.1,
          backoff_factor: 2,
          retry_statuses: [429, 500, 502, 503, 504]

        faraday.response :json

        faraday.adapter Faraday.default_adapter
      end
    end

    def base_url
      ENV.fetch(
        "BILLETTO_API_BASE_URL",
        "https://api.billetto.com"
      )
    end

    def handle_response(response)
      unless response.success?
        Rails.logger.error(
          "Billetto API returned #{response.status}"
        )

        raise Billetto::ApiError,
              "Billetto API request failed with status #{response.status}"
      end

      response.body
    end
  end
end