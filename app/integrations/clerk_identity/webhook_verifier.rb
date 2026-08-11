module ClerkIdentity
  # Verifies the Svix signature Clerk attaches to webhook requests.
  class WebhookVerifier
    TOLERANCE = 5.minutes

    def self.call(headers, raw_body)
      new(headers, raw_body).verify?
    end

    def initialize(headers, raw_body)
      @svix_id = headers["svix-id"]
      @svix_timestamp = headers["svix-timestamp"]
      @svix_signature = headers["svix-signature"]
      @raw_body = raw_body
    end

    def verify?
      return false unless svix_id && svix_timestamp && svix_signature
      return false unless timestamp_fresh?

      signed_content = "#{svix_id}.#{svix_timestamp}.#{raw_body}"
      expected = Base64.strict_encode64(OpenSSL::HMAC.digest("SHA256", secret, signed_content))

      svix_signature.split(" ").any? do |candidate|
        _version, signature = candidate.split(",", 2)
        signature && ActiveSupport::SecurityUtils.secure_compare(signature, expected)
      end
    end

    private

    attr_reader :svix_id, :svix_timestamp, :svix_signature, :raw_body

    def timestamp_fresh?
      Time.zone.at(svix_timestamp.to_i) > TOLERANCE.ago
    end

    def secret
      raw = ENV.fetch("CLERK_WEBHOOK_SECRET").delete_prefix("whsec_")
      Base64.decode64(raw)
    end
  end
end
