module Billetto
  # Test-env double - reads fixtures instead of hitting the real API.
  class FakeAdapter
    def initialize(events: nil)
      @events = events || JSON.parse(
        Rails.root.join("spec/fixtures/billetto/public_events.json").read
      )["data"]
    end

    def public_events(limit: 100)
      @events.first(limit)
    end
  end
end
