require "rails_helper"

RSpec.describe Voting::Ballot do
  let(:store) { Rails.configuration.event_store }

  it "starts with no vote" do
    ballot = described_class.load(store, event_tid: "event_1", voter_id: "voter_1")
    expect(ballot.current).to be_nil
    expect(ballot.expected_version).to eq(:none)
  end

  it "replays an upvote from its stream" do
    ballot = described_class.load(store, event_tid: "event_1", voter_id: "voter_1")
    store.publish(ballot.cast(:up), expected_version: ballot.expected_version)

    reloaded = described_class.load(store, event_tid: "event_1", voter_id: "voter_1")
    expect(reloaded.current).to eq(:up)
    expect(reloaded.expected_version).to eq(0)
  end

  it "raises when casting the same direction twice" do
    ballot = described_class.load(store, event_tid: "event_1", voter_id: "voter_1")
    store.publish(ballot.cast(:up), expected_version: ballot.expected_version)

    reloaded = described_class.load(store, event_tid: "event_1", voter_id: "voter_1")
    expect { reloaded.cast(:up) }.to raise_error(Voting::Ballot::AlreadyCast)
  end

  it "raises when withdrawing with nothing cast" do
    ballot = described_class.load(store, event_tid: "event_1", voter_id: "voter_1")
    expect { ballot.withdraw }.to raise_error(ArgumentError)
  end
end
