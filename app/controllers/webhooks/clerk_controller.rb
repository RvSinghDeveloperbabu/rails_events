module Webhooks
  class ClerkController < ActionController::API
    def create
      raw_body = request.body.read
      return head(:unauthorized) unless ClerkIdentity::WebhookVerifier.call(request.headers, raw_body)

      payload = JSON.parse(raw_body, symbolize_names: true)
      webhook = IncomingWebhook.create!(service: "clerk", data: payload)
      ClerkWebhookJob.perform_async(webhook.id)
      head :ok
    rescue JSON::ParserError
      head :bad_request
    end
  end
end
