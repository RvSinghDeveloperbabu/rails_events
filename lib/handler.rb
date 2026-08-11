module Handler
  module Subscribable
    def subscribes_to(*facts)
      @subscribed_facts = facts
    end

    def subscriptions
      { self => Array(@subscribed_facts) }
    end
  end

  # `include Handler.async(queue: "low")` turns the class into a Sidekiq job
  # whose #perform re-hydrates the fact and hands it to #call.
  def self.async(queue: "default", retry_count: 10)
    Module.new do
      define_singleton_method(:included) do |host|
        host.include(Sidekiq::Job)
        host.include(EventStoreInjector)
        host.include(CommandBusInjector)
        host.extend(Subscribable)
        host.sidekiq_options(queue: queue, retry: retry_count)

        host.class_eval do
          # payload's serializer must match SidekiqScheduler's (event_store.rb).
          def perform(payload)
            call(event_store.deserialize(serializer: SymbolizedJson, **payload.symbolize_keys))
          end
        end
      end
    end
  end
end
