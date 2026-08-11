require "rails_helper"

RSpec.describe EventVoteTally::Projector do
  let(:command_bus) { Rails.configuration.command_bus }
  let(:store) { Rails.configuration.event_store }

  def cast(event, voter_id, direction)
    command_bus.call(Voting::CastVote.new(event_tid: event.tid, voter_id: voter_id, direction: direction))
  end

  it "counts up and down votes separately" do
    event = create(:catalog_event)
    cast(event, "user_1", "up")
    cast(event, "user_2", "up")
    cast(event, "user_3", "down")

    tally = EventVoteTally::Tally.find_by(event_tid: event.tid)
    expect(tally).to have_attributes(upvotes: 2, downvotes: 1)
  end

  it "produces the same result when rebuilt from the stream" do
    event = create(:catalog_event)
    cast(event, "user_1", "up")
    cast(event, "user_2", "up")
    cast(event, "user_3", "down")
    cast(event, "user_1", "down") # switches sides

    before = EventVoteTally::Tally.find_by(event_tid: event.tid).attributes.slice("upvotes", "downvotes")

    EventVoteTally::Tally.delete_all
    store.read.stream("Event$#{event.tid}").each { |fact| described_class.new.call(fact) }

    after = EventVoteTally::Tally.find_by(event_tid: event.tid).attributes.slice("upvotes", "downvotes")
    expect(after).to eq(before)
  end
end
