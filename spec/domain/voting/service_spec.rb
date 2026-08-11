require "rails_helper"

RSpec.describe Voting::Service do
  let(:event) { create(:catalog_event) }
  let(:store) { Rails.configuration.event_store }
  let(:command_bus) { Rails.configuration.command_bus }

  def cast_up(event, voter_id)
    command_bus.call(Voting::CastVote.new(event_tid: event.tid, voter_id: voter_id, direction: "up"))
  end

  def cast_down(event, voter_id)
    command_bus.call(Voting::CastVote.new(event_tid: event.tid, voter_id: voter_id, direction: "down"))
  end

  it "publishes EventUpvoted with the voter id attached" do
    cast_up(event, "user_123")

    expect(store).to have_published(
      an_event(Voting::EventUpvoted).with_data(event_tid: event.tid, voter_id: "user_123")
    ).in_stream("Event$#{event.tid}")
  end

  it "links the fact into the voter's stream for traceability" do
    cast_up(event, "user_123")
    expect(store.read.stream("Voter$user_123").count).to eq(1)
  end

  it "is idempotent when the same vote is submitted twice" do
    cast_up(event, "user_123")
    expect { cast_up(event, "user_123") }.not_to change {
      store.read.stream("Event$#{event.tid}").count
    }
  end

  it "withdraws then re-casts when switching direction, without double counting" do
    cast_up(event, "user_123")
    cast_down(event, "user_123")

    types = store.read.stream("Event$#{event.tid}").to_a.map(&:class)
    expect(types).to eq([ Voting::EventUpvoted, Voting::VoteWithdrawn, Voting::EventDownvoted ])
  end

  it "withdraws a cast vote" do
    cast_up(event, "user_123")
    command_bus.call(Voting::WithdrawVote.new(event_tid: event.tid, voter_id: "user_123"))

    ballot = Voting::Ballot.load(store, event_tid: event.tid, voter_id: "user_123")
    expect(ballot.current).to be_nil
  end

  it "rejects a concurrent duplicate via optimistic locking" do
    ballot = Voting::Ballot.load(store, event_tid: event.tid, voter_id: "user_123")
    cast_up(event, "user_123")

    expect {
      store.publish(ballot.cast(:up), expected_version: ballot.expected_version)
    }.to raise_error(RubyEventStore::WrongExpectedEventVersion)
  end

  it "raises RecordNotFound when the event does not exist" do
    expect {
      command_bus.call(Voting::CastVote.new(event_tid: "missing", voter_id: "user_123", direction: "up"))
    }.to raise_error(ActiveRecord::RecordNotFound)
  end
end
