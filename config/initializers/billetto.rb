# Test env overrides this with Billetto::FakeAdapter - see config/environments/test.rb.
Rails.application.config.to_prepare do
  next if Rails.env.test?

  Rails.configuration.billetto = Billetto::Adapter.new(
    api_key: ENV.fetch("BILLETTO_API_KEY") { "missing" unless Rails.env.production? },
    api_secret: ENV.fetch("BILLETTO_API_SECRET") { "missing" unless Rails.env.production? },
    base_url: ENV.fetch("BILLETTO_API_BASE_URL", "https://billetto.dk/api/v3/")
  )
end
