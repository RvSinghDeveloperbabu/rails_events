module Voting
  class EventUpvoted < Fact
    SCHEMA = { tid: String, event_tid: String, voter_id: String }.freeze

    def stream_names
      [ "Ballot$#{data.fetch(:tid)}", "Event$#{data.fetch(:event_tid)}", "Voter$#{data.fetch(:voter_id)}" ]
    end
  end

  class EventDownvoted < Fact
    SCHEMA = { tid: String, event_tid: String, voter_id: String }.freeze

    def stream_names
      [ "Ballot$#{data.fetch(:tid)}", "Event$#{data.fetch(:event_tid)}", "Voter$#{data.fetch(:voter_id)}" ]
    end
  end

  class VoteWithdrawn < Fact
    # from: "up"/"down" - which counter to decrement.
    SCHEMA = { tid: String, event_tid: String, voter_id: String, from: String }.freeze

    def stream_names
      [ "Ballot$#{data.fetch(:tid)}", "Event$#{data.fetch(:event_tid)}", "Voter$#{data.fetch(:voter_id)}" ]
    end
  end

  def self.subscriptions
    {}
  end
end
