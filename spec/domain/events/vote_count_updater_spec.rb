require "rails_helper"

RSpec.describe Events::VoteCountUpdater do
  let!(:event) do
    Event.create!(
      billetto_id: "test-#{SecureRandom.uuid}",
      title: "Test Event",
      starts_at: Time.current
    )
  end

  subject(:updater) { described_class.new }

  describe "#call" do
    context "when a user votes up for the first time" do
      it "increments upvotes" do
        updater.call(
          event_id: event.id,
          previous_vote: nil,
          new_vote: "up"
        )

        count = EventVoteCount.find_by(event_id: event.id)

        expect(count.upvotes).to eq(1)
        expect(count.downvotes).to eq(0)
      end
    end

    context "when a user votes down for the first time" do
      it "increments downvotes" do
        updater.call(
          event_id: event.id,
          previous_vote: nil,
          new_vote: "down"
        )

        count = EventVoteCount.find_by(event_id: event.id)

        expect(count.upvotes).to eq(0)
        expect(count.downvotes).to eq(1)
      end
    end

    context "when a user changes from up to down" do
      it "decrements upvotes and increments downvotes" do
        updater.call(
          event_id: event.id,
          previous_vote: nil,
          new_vote: "up"
        )

        updater.call(
          event_id: event.id,
          previous_vote: "up",
          new_vote: "down"
        )

        count = EventVoteCount.find_by(event_id: event.id)

        expect(count.upvotes).to eq(0)
        expect(count.downvotes).to eq(1)
      end
    end

    context "when a user changes from down to up" do
      it "decrements downvotes and increments upvotes" do
        updater.call(
          event_id: event.id,
          previous_vote: nil,
          new_vote: "down"
        )

        updater.call(
          event_id: event.id,
          previous_vote: "down",
          new_vote: "up"
        )

        count = EventVoteCount.find_by(event_id: event.id)

        expect(count.upvotes).to eq(1)
        expect(count.downvotes).to eq(0)
      end
    end

    context "when the vote does not change" do
      it "does not modify the counts" do
        updater.call(
          event_id: event.id,
          previous_vote: nil,
          new_vote: "up"
        )

        updater.call(
          event_id: event.id,
          previous_vote: "up",
          new_vote: "up"
        )

        count = EventVoteCount.find_by(event_id: event.id)

        expect(count.upvotes).to eq(1)
        expect(count.downvotes).to eq(0)
      end
    end
  end
end