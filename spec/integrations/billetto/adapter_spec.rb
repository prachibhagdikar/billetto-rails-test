require "rails_helper"

RSpec.describe Billetto::Adapter do
  subject(:adapter) do
    described_class.new(
      api_key: "test-key",
      api_secret: "test-secret",
      base_url: "https://billetto.dk"
    )
  end

  describe "#events" do
    it "fetches events from Billetto" do
      stub_request(
        :get,
        "https://billetto.dk/api/v3/organiser/events"
      ).with(
        headers: {
          "Accept" => "application/json",
          "Api-Keypair" => "test-key",
          "Authorization" => "Bearer test-secret"
        }
      ).to_return(
        status: 200,
        body: {
          object: "list",
          data: [
            {
              id: "1982891",
              name: "Test Event",
              starts_at: "2026-08-28T11:00:00.000Z"
            }
          ],
          has_more: false,
          total: 1
        }.to_json,
        headers: {
          "Content-Type" => "application/json"
        }
      )

      result = adapter.events

      expect(result["object"]).to eq("list")
      expect(result["total"]).to eq(1)
      expect(result["data"].first["id"]).to eq("1982891")
      expect(result["data"].first["name"]).to eq("Test Event")
    end
    it "raises AuthenticationError when Billetto returns 401" do
        stub_request(
            :get,
            "https://billetto.dk/api/v3/organiser/events"
        ).with(
            headers: {
                "Accept" => "application/json",
                "Api-Keypair" => "test-key",
                "Authorization" => "Bearer test-secret"
            }
            ).to_return(
                status: 401,
                body: {
                error: {
                    message: "Missing access key id",
                    type: "authentication_error"
                }
            }.to_json,
            headers: {
            "Content-Type" => "application/json"
            }
        )
        expect {
            adapter.events
        }.to raise_error(
            Billetto::Errors::AuthenticationError
        )
    end
    it "raises InvalidResponseError when Billetto returns invalid JSON" do
        stub_request(
            :get,
            "https://billetto.dk/api/v3/organiser/events"
        ).with(
            headers: {
            "Accept" => "application/json",
            "Api-Keypair" => "test-key",
            "Authorization" => "Bearer test-secret"
            }
        ).to_return(
            status: 200,
            body: "<!DOCTYPE html><html>Billetto</html>",
            headers: {
            "Content-Type" => "text/html"
            }
        )
        expect {
            adapter.events
        }.to raise_error(
            Billetto::Errors::InvalidResponseError
        )
    end
  end
end