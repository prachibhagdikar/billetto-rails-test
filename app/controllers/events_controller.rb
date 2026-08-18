class EventsController < ApplicationController
  before_action :require_clerk_session!, only: :vote

  def index
    @events = Event.order(starts_at: :asc)

    @vote_counts =
      EventVoteCount
        .where(event_id: @events.map(&:id))
        .index_by(&:event_id)
  end

  def vote
    user_id = clerk.user.id

    Rails.logger.info(
      "Voting user: #{user_id}"
    )

    vote = Events::Vote.new(
      event_id: params[:id],
      user_id: user_id,
      vote: params[:vote]
    )

    if vote.valid?
      vote.call
      redirect_to events_path,
                  notice: "Your vote has been recorded."
    else
      redirect_to events_path,
                  alert: vote.errors.full_messages.to_sentence
    end
  end

  def import
    BillettoEventsImportJob.perform_later

    redirect_to events_path,
                notice: "Event import has been started."
  end
end