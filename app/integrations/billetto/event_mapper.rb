module Billetto
    class EventMapper
        def self.call(data)
            new(data).call
        end

        def initialize(data)
            @data = data
        end

        def call
            {
                billetto_id: data.fetch("id").to_s,
                title: data["name"],
                starts_at: parse_time(data["starts_at"]),
                description: data["description"],
                image_url: data["image_url"]
            }
            rescue KeyError => e
            raise Errors::InvalidResponseError,
                    "Missing required Billetto event field: #{e.key}"
        end

        private

        attr_reader :data

        def parse_time(value)
            return nil if value.blank?

            Time.zone.parse(value)
        end
    end
end
