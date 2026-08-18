module Billetto
    class Adapter
        def initialize(api_key:, api_secret: nil, base_url:)

            @api_key = api_key

            @api_secret = api_secret

            @base_url = base_url

        end
        def events
            response = get("/api/v3/organiser/events")
            unless response.is_a?(Net::HTTPSuccess)
                if response.code.to_i == 401
                    raise Errors::AuthenticationError,
                        "Billetto authentication failed"
                end
                raise Errors::ApiError,
                    "Billetto API returned #{response.code}"
            end
            begin
                JSON.parse(response.body)
            rescue JSON::ParserError => e
                raise Errors::InvalidResponseError,
                    "Billetto returned invalid JSON: #{e.message}"
            end
        end

        private

        attr_reader :api_key, :api_secret, :base_url

        def get(path)
        uri = URI.join(base_url, path)

        request = Net::HTTP::Get.new(uri)
        request["Accept"] = "application/json"
        request["Api-Keypair"] = api_key
        request["Authorization"] = "Bearer #{api_secret}" if api_secret.present?

        Net::HTTP.start(
            uri.host,
            uri.port,
            use_ssl: true
        ) do |http|
            http.request(request)
        end
        end
    end
end
