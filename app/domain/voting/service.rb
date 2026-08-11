module Voting
  class Service
    include Command::Handler

    handles CastVote, :cast_vote
    handles WithdrawVote, :withdraw_vote

    private

    def cast_vote(cmd)
      Catalog::Event.find_by!(tid: cmd.event_tid)

      direction = cmd.direction.to_sym
      ballot = Ballot.load(event_store, event_tid: cmd.event_tid, voter_id: cmd.voter_id)
      return if ballot.current == direction

      if ballot.current
        event_store.publish(ballot.withdraw, expected_version: ballot.expected_version)
        ballot = Ballot.load(event_store, event_tid: cmd.event_tid, voter_id: cmd.voter_id)
      end

      event_store.publish(ballot.cast(direction), expected_version: ballot.expected_version)
    end

    def withdraw_vote(cmd)
      ballot = Ballot.load(event_store, event_tid: cmd.event_tid, voter_id: cmd.voter_id)
      return if ballot.current.nil?

      event_store.publish(ballot.withdraw, expected_version: ballot.expected_version)
    end
  end
end
