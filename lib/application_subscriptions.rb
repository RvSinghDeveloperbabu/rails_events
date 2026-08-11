# Wires every module's subscriptions onto the event store.
class ApplicationSubscriptions
  def self.call(event_store)
    handlers.each { |handler, facts| event_store.subscribe(handler, to: facts) }
  end

  def self.handlers
    {}
      .merge(Catalog.subscriptions)
      .merge(Voting.subscriptions)
      .merge(EventVoteTally.subscriptions)
  end
end
