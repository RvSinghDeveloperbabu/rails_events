module Command
  module Attributes
    extend ActiveSupport::Concern

    included do
      include ActiveModel::Model
      include ActiveModel::Attributes
    end
  end

  module Executable
    extend ActiveSupport::Concern
    include Attributes

    included do
      include EventStoreInjector
      include CommandBusInjector
    end

    def call
      raise NotImplementedError, "#{self.class.name} must implement #call"
    end
  end

  module Handler
    extend ActiveSupport::Concern

    included do
      include EventStoreInjector
      include CommandBusInjector
    end

    class_methods do
      def handles(command_class, method_name)
        registrations[command_class] = method_name
      end

      def registrations
        @registrations ||= {}
      end

      def register_on(bus, instance = new)
        registrations.each do |command_class, method_name|
          bus.register(command_class) { |cmd| instance.send(method_name, cmd) }
        end
      end
    end
  end
end
