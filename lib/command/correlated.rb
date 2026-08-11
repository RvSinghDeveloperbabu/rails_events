module Command
  # Assigns a correlation id to the dispatch (inherited from an outer one,
  # if any) so every fact published while handling it traces back to it.
  class Correlated
    def initialize(next_bus)
      @next_bus = next_bus
    end

    def call(command)
      parent = CorrelationContext.current
      correlation_id = parent&.fetch(:correlation_id) || SecureRandom.uuid
      CorrelationContext.current = { correlation_id: correlation_id, causation_id: correlation_id }
      @next_bus.call(command)
    ensure
      CorrelationContext.current = parent
    end

    delegate :register, to: :@next_bus
  end
end
