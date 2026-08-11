Clerk.configure do |config|
  config.secret_key = ENV.fetch("CLERK_SECRET_KEY") { "sk_test_placeholder" unless Rails.env.production? }
  config.publishable_key = ENV.fetch("CLERK_PUBLISHABLE_KEY") { "pk_test_placeholder" unless Rails.env.production? }
  config.excluded_routes = [ "/up", "/webhooks/clerk" ]
end
