# Thread-local correlation/causation ids for the current command dispatch,
# set by Command::Correlated and read by FactPublisher.
class CorrelationContext
  class << self
    def current
      Thread.current[:command_correlation_context]
    end

    def current=(value)
      Thread.current[:command_correlation_context] = value
    end
  end
end
