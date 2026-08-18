FactoryBot.define do
  factory :event do
    billetto_id { SecureRandom.uuid }
    title { "Ruby Conference" }
    starts_at { 2.days.from_now }
    description { "A Ruby conference." }
    image_url { "https://example.com/image.jpg" }
  end
end