module Catalog
  class EventIngested < Fact
    SCHEMA = { tid: String, external_id: String, title: String, starts_at: Time }.freeze

    def stream_names
      [ "Event$#{data.fetch(:tid)}", "Catalog$ingested" ]
    end
  end

  class EventDetailsChanged < Fact
    SCHEMA = { tid: String, changed: Hash }.freeze

    def stream_names
      [ "Event$#{data.fetch(:tid)}" ]
    end
  end

  def self.subscriptions
    {}
  end
end
