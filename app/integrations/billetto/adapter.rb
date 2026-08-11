module Billetto
  class Adapter
    # billetto.dk is the real API host - api.billetto.com is docs only.
    # base_url keeps its trailing slash and the path below has none:
    # Faraday/URI treats a leading slash as absolute and drops /api/v3.
    def initialize(api_key:, api_secret:, base_url: "https://billetto.dk/api/v3/", timeout: 5)
      @conn = Faraday.new(url: base_url) do |f|
        f.request :json
        f.request :retry, max: 3, interval: 0.3, backoff_factor: 2,
                           retry_statuses: [ 429, 500, 502, 503, 504 ]
        f.response :json
        f.options.timeout = timeout
        f.options.open_timeout = 2
        f.headers["Api-Keypair"] = "#{api_key}:#{api_secret}"
      end
    end

    def public_events(limit: 100)
      response = @conn.get("public/events", { limit: limit })
      handle(response)
    rescue Faraday::TimeoutError, Faraday::ConnectionFailed => e
      raise TransportError, e.message
    end

    private

    def handle(response)
      case response.status
      when 200 then Array(response.body["data"])
      when 401, 403 then raise Unauthorized, "Billetto rejected the credentials"
      when 429 then raise RateLimited, "Billetto rate limit hit"
      else raise Error, "Billetto returned #{response.status}"
      end
    end
  end
end
