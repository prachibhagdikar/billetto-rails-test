FactoryBot.define do
  factory :event_vote_count do
    event { nil }
    upvotes { 1 }
    downvotes { 1 }
  end
end
