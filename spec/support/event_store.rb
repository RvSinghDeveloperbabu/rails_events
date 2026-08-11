# In-memory store per example keeps specs fast and Postgres-independent.
RSpec.configure do |config|
  config.include RubyEventStore::RSpec::Matchers

  config.around(:each) do |example|
    dispatcher = RubyEventStore::ComposedDispatcher.new(
      RubyEventStore::ImmediateDispatcher.new(
        scheduler: RubyEventStore::SidekiqScheduler.new(serializer: SymbolizedJson)
      ),
      RubyEventStore::SyncScheduler.new
    )

    Rails.configuration.event_store = FactPublisher.new(
      RailsEventStore::Client.new(
        repository: RubyEventStore::InMemoryRepository.new,
        message_broker: RubyEventStore::Broker.new(dispatcher: dispatcher)
      )
    )
    ApplicationSubscriptions.call(Rails.configuration.event_store)
    example.run
  end
end
