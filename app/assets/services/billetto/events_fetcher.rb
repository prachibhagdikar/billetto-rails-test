module Billetto
  class EventsFetcher
    # Replace this with the exact path from the
    # Billetto API documentation.
    EVENTS_PATH = "/reference/list-public-events"

    def initialize(client: Billetto::Client.new)
      @client = client
    end

    def call
      response = @client.get(EVENTS_PATH)

      extract_events(response)
    end

    private

    def extract_events(response)
      events =
        if response.is_a?(Hash)
          response["events"] || response[:events]
        end

      unless events.is_a?(Array)
        raise Billetto::ApiError,
              "Invalid events response from Billetto"
      end

      events
    end
  end
end