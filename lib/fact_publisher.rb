# Callers just say `event_store.publish(fact)` - the fact decides where it lands.
class FactPublisher
  def initialize(client)
    @client = client
  end

  def publish(fact, expected_version: :any)
    fact.metadata[:correlation_id] ||= CorrelationContext.current&.fetch(:correlation_id, nil)
    fact.metadata[:causation_id] ||= CorrelationContext.current&.fetch(:causation_id, nil)

    main, *linked = fact.stream_names
    @client.publish(fact, stream_name: main, expected_version: expected_version)
    linked.each { |stream| @client.link(fact.event_id, stream_name: stream) }
    fact
  end

  # with_request_metadata is called directly by RailsEventStore::Middleware.
  delegate :read, :subscribe, :deserialize, :link, :with_request_metadata, to: :@client
end
