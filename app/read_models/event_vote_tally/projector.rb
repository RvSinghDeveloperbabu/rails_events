module EventVoteTally
  class Projector
    # Runs inline, in the same DB transaction as the vote, not via Sidekiq -
    # so the count is already correct by the time the page redirects back.
    extend Handler::Subscribable

    subscribes_to Voting::EventUpvoted, Voting::EventDownvoted, Voting::VoteWithdrawn

    def self.call(fact)
      new.call(fact)
    end

    def call(fact)
      event_tid = fact.data.fetch(:event_tid)

      ApplicationRecord.transaction do
        tally = Tally.find_or_create_by!(event_tid: event_tid)
        tally.lock!
        apply(tally, fact)
        tally.save!
      end
    end

    private

    def apply(tally, fact)
      case fact
      when Voting::EventUpvoted
        tally.upvotes += 1
      when Voting::EventDownvoted
        tally.downvotes += 1
      when Voting::VoteWithdrawn
        if fact.data.fetch(:from) == "up"
          tally.upvotes = [ tally.upvotes - 1, 0 ].max
        else
          tally.downvotes = [ tally.downvotes - 1, 0 ].max
        end
      end
    end
  end
end
