module Events
  class EventDownvoted
    attr_reader :data

    def initialize(event_id:, user_id:)
      @data = {
        event_id: event_id,
        user_id: user_id
      }
    end
  end
end