module EventVoteTally
  class Tally < ApplicationRecord
    self.table_name = "event_vote_tallies"
  end
end
