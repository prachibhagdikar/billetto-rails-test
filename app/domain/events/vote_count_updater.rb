module Events
  class VoteCountUpdater
    def call(event_id:, previous_vote:, new_vote:)
      return if previous_vote == new_vote

      count = EventVoteCount.lock.find_or_initialize_by(
        event_id: event_id
      )

      case previous_vote
      when "up"
        count.upvotes -= 1
      when "down"
        count.downvotes -= 1
      end

      case new_vote
      when "up"
        count.upvotes += 1
      when "down"
        count.downvotes += 1
      end

      count.save!
    end
  end
end