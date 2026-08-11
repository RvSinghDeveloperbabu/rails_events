Rails.application.config.to_prepare do
  bus = Command::Bus.new
  Rails.configuration.command_bus =
    Command::Instrumented.new(Command::Correlated.new(Command::InTransaction.new(bus)))

  ApplicationCommands.register_commands(bus)
end
