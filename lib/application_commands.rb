# Registers every Command::Handler-based service on the bus. Executable
# commands need no registration - the bus runs them itself.
class ApplicationCommands
  def self.register_commands(bus)
    Catalog::Service.register_on(bus)
    Voting::Service.register_on(bus)
  end
end
