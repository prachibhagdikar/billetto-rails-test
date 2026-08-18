Rails.application.config.to_prepare do
  Rails.configuration.billetto =
    Rails.application.config.x.billetto_adapter =
        Billetto::Adapter.new(

            api_key: ENV.fetch("BILLETTO_API_KEY"),

            api_secret: ENV["BILLETTO_API_SECRET"],

            base_url: ENV.fetch(

            "BILLETTO_API_BASE_URL",

            "https://billetto.dk"

            )
        )
end