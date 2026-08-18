module Events
  class Vote
    include ActiveModel::Model
    include ActiveModel::Attributes

    attribute :event_id, :integer
    attribute :user_id, :string
    attribute :vote, :string

    validates :event_id, :user_id, :vote, presence: true

    validates :vote,
              inclusion: {
                in: %w[up down]
              }

    def call
      event = Event.find(event_id)

      Event.transaction do
        existing_vote = EventVote.lock.find_or_initialize_by(
          event_id: event.id,
          user_id: user_id
        )

        previous_vote = existing_vote.vote

        existing_vote.vote = vote
        existing_vote.save!

        VoteCountUpdater.new.call(
          event_id: event.id,
          previous_vote: previous_vote,
          new_vote: vote
        )
      end
    end
  end
end