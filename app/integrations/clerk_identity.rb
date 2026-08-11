module ClerkIdentity
  class UserRegistered < Fact
    SCHEMA = { clerk_user_id: String, email: String }.freeze

    def stream_names
      [ "User$#{data.fetch(:clerk_user_id)}" ]
    end
  end

  def self.subscriptions
    {}
  end

  Error = Class.new(StandardError)
  InvalidWebhookSignature = Class.new(Error)
end
