module Billetto
  # Run via `rake catalog:ingest`.
  class ImportEvents
    include Command::Executable

    def call
      Billetto.adapter.public_events.each do |payload|
        attributes = EventMapper.call(payload)
        raise MalformedPayload, attributes.errors.full_messages.to_sentence if attributes.invalid?

        command_bus.call(attributes.to_command)
      end
    end
  end
end
