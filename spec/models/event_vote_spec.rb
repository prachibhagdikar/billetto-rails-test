require "rails_helper"

RSpec.describe EventVote, type: :model do
  subject(:event_vote) do
    described_class.new(
      event: event,
      user_id: "user-1",
      vote: "up"
    )
  end

  let(:event) { Event.create!(
    billetto_id: "test-#{SecureRandom.uuid}",
    title: "Test Event",
    starts_at: Time.current
  ) }

  describe "validations" do
    it "is valid with valid attributes" do
      expect(event_vote).to be_valid
    end

    it "requires a user" do
      event_vote.user_id = nil

      expect(event_vote).not_to be_valid
    end

    it "accepts up as a vote" do
      event_vote.vote = "up"

      expect(event_vote).to be_valid
    end

    it "accepts down as a vote" do
      event_vote.vote = "down"

      expect(event_vote).to be_valid
    end

    it "rejects an invalid vote" do
      event_vote.vote = "invalid"

      expect(event_vote).not_to be_valid
    end

    it "does not allow the same user to vote twice for an event" do
      event_vote.save!

      duplicate = described_class.new(
        event: event,
        user_id: "user-1",
        vote: "down"
      )

      expect(duplicate).not_to be_valid
    end
  end
end