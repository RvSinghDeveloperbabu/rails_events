require "rails_helper"

RSpec.describe "Event store persistence" do
  # Specs default to an in-memory store (spec/support/event_store.rb) for
  # speed, which can't catch a serializer/column mismatch - this spec opts
  # into the real repository to prove persistence actually works.
  around do |example|
    repository = RubyEventStore::ActiveRecord::EventRepository.new(serializer: SymbolizedJson)
    real_store = FactPublisher.new(RailsEventStore::Client.new(repository: repository))

    original = Rails.configuration.event_store
    Rails.configuration.event_store = real_store
    example.run
  ensure
    Rails.configuration.event_store = original
  end

  it "publishes and reads back a fact through the real Postgres repository" do
    fact = Voting::EventUpvoted.strict(data: { tid: "ballot_abc", event_tid: "event_abc", voter_id: "voter_abc" })

    Rails.configuration.event_store.publish(fact)

    events = Rails.configuration.event_store.read.stream("Event$event_abc").to_a
    expect(events.first.data).to eq(tid: "ballot_abc", event_tid: "event_abc", voter_id: "voter_abc")
  end
end
