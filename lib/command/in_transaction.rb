module Command
  # Wraps command handling in a DB transaction, so a failed fact publish
  # never leaves the write model half-updated.
  class InTransaction
    def initialize(next_bus)
      @next_bus = next_bus
    end

    def call(command)
      ApplicationRecord.transaction { @next_bus.call(command) }
    end

    delegate :register, to: :@next_bus
  end
end
