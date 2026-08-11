module Voting
  class CastVote
    include Command::Attributes

    attribute :event_tid, :string
    attribute :voter_id, :string
    attribute :direction, :string

    validates :event_tid, presence: true
    validates :voter_id, presence: true
    validates :direction, inclusion: { in: %w[up down] }
  end
end
