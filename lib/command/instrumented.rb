module Command
  # Emits an ActiveSupport::Notifications event around every dispatch.
  class Instrumented
    def initialize(next_bus)
      @next_bus = next_bus
    end

    def call(command)
      ActiveSupport::Notifications.instrument("command.dispatched", command: command.class.name) do
        @next_bus.call(command)
      end
    end

    delegate :register, to: :@next_bus
  end
end
