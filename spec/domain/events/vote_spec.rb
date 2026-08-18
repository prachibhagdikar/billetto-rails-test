require "rails_helper"

RSpec.describe Events::Vote do
  let!(:event) do
    Event.create!(
      billetto_id: "test-#{SecureRandom.uuid}",
      title: "Test Event",
      starts_at: Time.current
    )
  end

  describe "#call" do
    context "when user votes up" do
      it "creates an upvote and increments the count" do
        described_class.new(
          event_id: event.id,
          user_id: "user-1",
          vote: "up"
        ).call

        vote = EventVote.find_by(
          event_id: event.id,
          user_id: "user-1"
        )

        count = EventVoteCount.find_by(
          event_id: event.id
        )

        expect(vote.vote).to eq("up")
        expect(count.upvotes).to eq(1)
        expect(count.downvotes).to eq(0)
      end
    end

    context "when user votes down" do
      it "creates a downvote and increments the count" do
        described_class.new(
          event_id: event.id,
          user_id: "user-1",
          vote: "down"
        ).call

        vote = EventVote.find_by(
          event_id: event.id,
          user_id: "user-1"
        )

        count = EventVoteCount.find_by(
          event_id: event.id
        )

        expect(vote.vote).to eq("down")
        expect(count.upvotes).to eq(0)
        expect(count.downvotes).to eq(1)
      end
    end

    context "when the same user votes up twice" do
      it "does not increment the count twice" do
        vote = described_class.new(
          event_id: event.id,
          user_id: "user-1",
          vote: "up"
        )

        vote.call
        vote.call

        count = EventVoteCount.find_by(
          event_id: event.id
        )

        expect(EventVote.where(
          event_id: event.id,
          user_id: "user-1"
        ).count).to eq(1)

        expect(count.upvotes).to eq(1)
        expect(count.downvotes).to eq(0)
      end
    end

    context "when user changes from up to down" do
      it "moves the vote from upvotes to downvotes" do
        described_class.new(
          event_id: event.id,
          user_id: "user-1",
          vote: "up"
        ).call

        described_class.new(
          event_id: event.id,
          user_id: "user-1",
          vote: "down"
        ).call

        vote = EventVote.find_by(
          event_id: event.id,
          user_id: "user-1"
        )

        count = EventVoteCount.find_by(
          event_id: event.id
        )

        expect(vote.vote).to eq("down")
        expect(count.upvotes).to eq(0)
        expect(count.downvotes).to eq(1)
      end
    end

    context "when user changes from down to up" do
      it "moves the vote from downvotes to upvotes" do
        described_class.new(
          event_id: event.id,
          user_id: "user-1",
          vote: "down"
        ).call

        described_class.new(
          event_id: event.id,
          user_id: "user-1",
          vote: "up"
        ).call

        vote = EventVote.find_by(
          event_id: event.id,
          user_id: "user-1"
        )

        count = EventVoteCount.find_by(
          event_id: event.id
        )

        expect(vote.vote).to eq("up")
        expect(count.upvotes).to eq(1)
        expect(count.downvotes).to eq(0)
      end
    end
  end
end