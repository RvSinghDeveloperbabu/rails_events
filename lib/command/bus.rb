module Command
  class Bus
    UnregisteredCommand = Class.new(StandardError)

    def initialize
      @handlers = {}
    end

    def register(command_class, callable = nil, &block)
      @handlers[command_class] = callable || block
      self
    end

    def call(command)
      if command.respond_to?(:invalid?) && command.invalid?
        raise ArgumentError, command.errors.full_messages.to_sentence
      end

      handler = @handlers[command.class]
      handler ||= ->(cmd) { cmd.call } if command.class.include?(Command::Executable)
      raise UnregisteredCommand, command.class.name unless handler

      handler.call(command)
    end
  end
end
