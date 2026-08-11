Rails.application.config.to_prepare do
  # jsonb columns reject YAML; see lib/symbolized_json.rb.
  repository = RubyEventStore::ActiveRecord::EventRepository.new(serializer: SymbolizedJson)

  # Handler.async (Sidekiq::Job) subscribers run through Sidekiq; everything
  # else runs in-process. ComposedDispatcher tries each in turn.
  dispatcher = RubyEventStore::ComposedDispatcher.new(
    RubyEventStore::ImmediateDispatcher.new(
      scheduler: RubyEventStore::SidekiqScheduler.new(serializer: SymbolizedJson)
    ),
    RubyEventStore::SyncScheduler.new
  )

  client = RailsEventStore::Client.new(
    repository: repository,
    message_broker: RubyEventStore::Broker.new(dispatcher: dispatcher)
  )

  Rails.configuration.event_store = FactPublisher.new(client)

  ApplicationSubscriptions.call(Rails.configuration.event_store)
end
