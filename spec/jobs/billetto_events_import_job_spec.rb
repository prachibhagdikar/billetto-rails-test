require "rails_helper"

RSpec.describe BillettoEventsImportJob, type: :job do
  describe "#perform" do
    it "runs the events importer" do
      importer = instance_double(EventsImporter)

      allow(EventsImporter)
        .to receive(:new)
        .and_return(importer)

      expect(importer)
        .to receive(:call)

      described_class.perform_now
    end
  end

  it "can be enqueued" do
    expect {
      described_class.perform_later
    }.to have_enqueued_job(described_class)
  end
end