class EventsImporter
  def initialize(fetcher: Billetto::EventsFetcher.new)
    @fetcher = fetcher
  end

  def call
    events = @fetcher.call
    imported_events = []
    events.each do |data|
      imported_events << import_event(data)
    end
    imported_events
  end

  private

  def import_event(data)
    event_data = normalize(data)
    event = Event.find_or_initialize_by(
      billetto_id: event_data.fetch(:billetto_id)
    )
    event.assign_attributes(event_data)
    event.save!
    event
  end

  def normalize(data)
    {
      billetto_id: data.fetch("id").to_s,
      title: data.fetch("title"),
      starts_at: data.fetch("start_time"),
      description: data["description"],
      image_url: data["image"]
    }

  rescue KeyError => e
    raise Billetto::ApiError,
          "Invalid event payload: missing #{e.key}"
  end
end