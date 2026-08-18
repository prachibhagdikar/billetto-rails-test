require 'rails_helper'

RSpec.describe Event, type: :model do
  describe "validations" do
    it "is valid with valid attributes" do
      event = Event.new(
        billetto_id: "123",
        title: "Ruby Conference",
        starts_at: Time.current
      )
      expect(event).to be_valid
    end

    it "requires a billetto_id" do
      event = Event.new(
        title: "Ruby Conference",
        starts_at: Time.current
      )
      expect(event).not_to be_valid
    end

    it "requires a title" do
      event = Event.new(
        billetto_id: "123",
        starts_at: Time.current
      )
      expect(event).not_to be_valid
    end

    it "requires a start date" do
      event = Event.new(
        billetto_id: "123",
        title: "Ruby Conference"
      )
      expect(event).not_to be_valid
    end

    it "requires billetto_id to be unique" do
      event = Event.create!(
        billetto_id: "123",
        title: "Test Event",
        starts_at: 1.day.from_now
      )

      duplicate = Event.new(
        billetto_id: event.billetto_id,
        title: "Another Event",
        starts_at: 2.days.from_now
      )
      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:billetto_id]).to include("has already been taken")
    end
  end
end
