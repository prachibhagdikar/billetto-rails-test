require "rails_helper"

RSpec.describe EventVoteCount, type: :model do
  describe "associations" do
    it "belongs to an event" do
      association = described_class.reflect_on_association(:event)

      expect(association.macro).to eq(:belongs_to)
    end
  end

  describe "validations" do
    it "requires an event" do
      vote_count = described_class.new(
        upvotes: 0,
        downvotes: 0
      )

      expect(vote_count).not_to be_valid
      expect(vote_count.errors[:event]).to be_present
    end
  end
end