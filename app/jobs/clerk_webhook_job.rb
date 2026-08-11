class ClerkWebhookJob
  include Sidekiq::Job

  sidekiq_options queue: "critical"

  def perform(webhook_id)
    webhook = IncomingWebhook.find(webhook_id)
    return if webhook.handled? # idempotent - safe for Sidekiq to retry

    data = webhook.data.with_indifferent_access

    if %w[user.created user.updated].include?(data[:type])
      Rails.configuration.command_bus.call(
        ClerkIdentity::RegisterUser.new(
          clerk_user_id: data.dig(:data, :id),
          email: data.dig(:data, :email_addresses, 0, :email_address),
          name: [ data.dig(:data, :first_name), data.dig(:data, :last_name) ].compact.join(" ").presence
        )
      )
    end

    webhook.mark_as_handled!(result: "ok")
  end
end
