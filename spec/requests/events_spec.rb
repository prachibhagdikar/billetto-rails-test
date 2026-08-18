require "rails_helper"

RSpec.describe "Events", type: :request do
  let!(:event) do
    Event.create!(
      billetto_id: "test-#{SecureRandom.uuid}",
      title: "Ruby Conference",
      starts_at: 1.day.from_now
    )
  end

  describe "GET /events" do
    it "returns the events page" do
      get events_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Ruby Conference")
    end
  end

  describe "POST /events/import" do
    it "enqueues the Billetto import job" do
      expect {
        post import_events_path
      }.to have_enqueued_job(BillettoEventsImportJob)
      expect(response).to redirect_to(events_path)
    end
  end

  describe "POST /events/:id/vote" do
    it "does not allow an unauthenticated user to vote" do
      post vote_event_path(event), params: {
        vote: "up"
      }

      expect(response).to have_http_status(:redirect)
      expect(response.location).to include("accounts.dev/sign-in")
    end

    it "allows an authenticated user to vote" do
      clerk_session = instance_double(
        "ClerkSession"
      )

      clerk_user = instance_double(
        "ClerkUser",
        id: "user_test_123"
      )

      clerk_client = instance_double(
        "ClerkClient",
        session: clerk_session,
        user: clerk_user
      )

      allow_any_instance_of(ApplicationController)
        .to receive(:clerk)
        .and_return(clerk_client)

      expect {
        post vote_event_path(event), params: {
          vote: "up"
        }
      }.to change(EventVote, :count).by(1)

      expect(response).to redirect_to(events_path)

      vote = EventVote.last

      expect(vote.event).to eq(event)
      expect(vote.user_id).to eq("user_test_123")
      expect(vote.vote).to eq("up")
    end
    it "rejects an invalid vote" do
      clerk_session = instance_double("ClerkSession")

      clerk_user = instance_double(
        "ClerkUser",
        id: "user_test_123"
      )

      clerk_client = instance_double(
        "ClerkClient",
        session: clerk_session,
        user: clerk_user
      )

      allow_any_instance_of(ApplicationController)
        .to receive(:clerk)
        .and_return(clerk_client)

      expect {
        post vote_event_path(event), params: {
          vote: "invalid"
        }
      }.not_to change(EventVote, :count)

      expect(response).to redirect_to(events_path)
    end
  end
end