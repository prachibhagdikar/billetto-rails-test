class EventsImporter
  def initialize(
    adapter: Rails.application.config.x.billetto_adapter,
    mapper: Billetto::EventMapper
  )
    @adapter = adapter
    @mapper = mapper
  end

  def call
    response = adapter.events

    events = response.fetch("data", [])

    events.each do |event_data|
      import_event(event_data)
    end

    events.size
  end

  private

  attr_reader :adapter, :mapper

  def import_event(event_data)
    attributes = mapper.call(event_data)

    event = Event.find_or_initialize_by(
      billetto_id: attributes.fetch(:billetto_id)
    )

    event.assign_attributes(attributes)
    event.save!
  end
end