class Event < ApplicationRecord
  validates :billetto_id, presence: true, uniqueness: true
  validates :title, presence: true
  validates :starts_at, presence: true
	has_many :event_votes, dependent: :destroy
end
