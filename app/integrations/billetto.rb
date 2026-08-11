module Billetto
  # Adapter in dev/prod, FakeAdapter in test (config/environments/test.rb).
  def self.adapter
    Rails.configuration.billetto
  end

  Error = Class.new(StandardError)
  TransportError = Class.new(Error)
  Unauthorized = Class.new(Error)
  RateLimited = Class.new(Error)
  MalformedPayload = Class.new(Error)
end
