require "rails_helper"

RSpec.describe EventsImporter do
  let(:adapter) do
    instance_double(Billetto::Adapter)
  end

  let(:response) do
    {
      "object" => "list",
      "data" => [
        {
          "id" => "123",
          "name" => "Ruby Conference",
          "starts_at" => "2026-09-10T10:00:00Z",
          "description" => "Ruby event",
          "image_url" => "https://example.com/image.jpg"
        }
      ],
      "has_more" => false,
      "total" => 1
    }
  end

  before do
    allow(adapter)
      .to receive(:events)
      .and_return(response)
  end

  it "imports events" do
    expect {
      described_class.new(adapter: adapter).call
    }.to change(Event, :count).by(1)

    event = Event.find_by(billetto_id: "123")

    expect(event).to be_present
    expect(event.title).to eq("Ruby Conference")
    expect(event.starts_at).to eq(
      Time.zone.parse("2026-09-10T10:00:00Z")
    )
    expect(event.description).to eq("Ruby event")
    expect(event.image_url).to eq("https://example.com/image.jpg")
  end

  it "does not create duplicates" do
    importer = described_class.new(adapter: adapter)

    importer.call

    expect {
      importer.call
    }.not_to change(Event, :count)

    expect(
      Event.where(billetto_id: "123").count
    ).to eq(1)
  end

  it "returns the number of imported events" do
    result = described_class
      .new(adapter: adapter)
      .call

    expect(result).to eq(1)
  end
end