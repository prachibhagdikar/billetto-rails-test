class BillettoEventsImportJob < ApplicationJob
  queue_as :default

  def perform
    EventsImporter.new.call
  end
end