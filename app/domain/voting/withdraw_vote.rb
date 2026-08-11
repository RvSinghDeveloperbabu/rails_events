module Voting
  class WithdrawVote
    include Command::Attributes

    attribute :event_tid, :string
    attribute :voter_id, :string

    validates :event_tid, presence: true
    validates :voter_id, presence: true
  end
end
