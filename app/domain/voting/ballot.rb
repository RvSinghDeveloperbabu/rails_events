module Voting
  class Ballot
    AlreadyCast = Class.new(StandardError)

    attr_reader :tid, :event_tid, :voter_id, :current, :version

    def self.load(event_store, event_tid:, voter_id:)
      tid = "ballot_#{Digest::SHA256.hexdigest("#{event_tid}:#{voter_id}")[0, 24]}"
      facts = event_store.read.stream("Ballot$#{tid}").to_a
      new(tid: tid, event_tid: event_tid, voter_id: voter_id).tap { |ballot| ballot.replay(facts) }
    end

    def initialize(tid:, event_tid:, voter_id:)
      @tid = tid
      @event_tid = event_tid
      @voter_id = voter_id
      @current = nil
      @version = -1
    end

    def replay(facts)
      facts.each do |fact|
        @current =
          case fact
          when EventUpvoted then :up
          when EventDownvoted then :down
          when VoteWithdrawn then nil
          end
        @version += 1
      end
      self
    end

    def cast(direction)
      raise AlreadyCast, "vote unchanged" if direction == current

      klass = direction == :up ? EventUpvoted : EventDownvoted
      klass.strict(data: { tid: tid, event_tid: event_tid, voter_id: voter_id })
    end

    def withdraw
      raise ArgumentError, "no vote to withdraw" unless current

      VoteWithdrawn.strict(data: { tid: tid, event_tid: event_tid, voter_id: voter_id, from: current.to_s })
    end

    def expected_version
      version.negative? ? :none : version
    end
  end
end
