require "rails_helper"

RSpec.describe Billetto::EventMapper do
  describe ".call" do
    it "maps Billetto event data" do
      data = {
        "id" => "123",
        "name" => "Ruby Conference",
        "starts_at" => "2026-09-10T10:00:00Z",
        "description" => "Ruby event",
        "image_url" => "https://example.com/image.jpg"
      }

      result = described_class.call(data)

      expect(result).to eq(
        billetto_id: "123",
        title: "Ruby Conference",
        starts_at: Time.zone.parse("2026-09-10T10:00:00Z"),
        description: "Ruby event",
        image_url: "https://example.com/image.jpg"
      )
    end

    it "converts the Billetto id to a string" do
      data = {
        "id" => 123,
        "name" => "Ruby Conference",
        "starts_at" => nil,
        "description" => nil,
        "image_url" => nil
      }

      result = described_class.call(data)

      expect(result[:billetto_id]).to eq("123")
    end

    it "raises an error when required data is missing" do
      expect {
        described_class.call(
          "name" => "Ruby Conference"
        )
      }.to raise_error(
        Billetto::Errors::InvalidResponseError,
        "Missing required Billetto event field: id"
      )
    end
  end
end