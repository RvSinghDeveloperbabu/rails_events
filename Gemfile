source "https://rubygems.org"

# Bundle edge Rails instead: gem "rails", github: "rails/rails", branch: "main"
gem "rails", "~> 8.1.3", ">= 8.1.3.1"
# The modern asset pipeline for Rails [https://github.com/rails/propshaft]
gem "propshaft"
# Use postgresql as the database for Active Record
gem "pg", "~> 1.1"
# Use the Puma web server [https://github.com/puma/puma]
gem "puma", ">= 5.0"
# Background job processor backed by Redis [https://github.com/sidekiq/sidekiq]
gem "sidekiq"
# Use JavaScript with ESM import maps [https://github.com/rails/importmap-rails]
gem "importmap-rails"
# Hotwire's SPA-like page accelerator [https://turbo.hotwired.dev]
gem "turbo-rails"
# Hotwire's modest JavaScript framework [https://stimulus.hotwired.dev]
gem "stimulus-rails"
# Utility-first CSS framework [https://github.com/rails/tailwindcss-rails]
gem "tailwindcss-rails"
# Build JSON APIs with ease [https://github.com/rails/jbuilder]
gem "jbuilder"

# Use Active Model has_secure_password [https://guides.rubyonrails.org/active_model_basics.html#securepassword]
# gem "bcrypt", "~> 3.1.7"

# Windows does not include zoneinfo files, so bundle the tzinfo-data gem
gem "tzinfo-data", platforms: %i[ windows jruby ]

# Use the database-backed adapters for Rails.cache, Active Job, and Action Cable
gem "solid_cache"
gem "solid_queue"
gem "solid_cable"

# Reduces boot times through caching; required in config/boot.rb
gem "bootsnap", require: false

# Deploy this application anywhere as a Docker container [https://kamal-deploy.org]
gem "kamal", require: false

# Add HTTP asset caching/compression and X-Sendfile acceleration to Puma [https://github.com/basecamp/thruster/]
gem "thruster", require: false

# Use Active Storage variants [https://guides.rubyonrails.org/active_storage_overview.html#transforming-images]
gem "image_processing", "~> 2.0"

group :development, :test do
  # See https://guides.rubyonrails.org/debugging_rails_applications.html#debugging-with-the-debug-gem
  gem "debug", platforms: %i[ mri windows ], require: "debug/prelude"

  # Audits gems for known security defects (use config/bundler-audit.yml to ignore issues)
  gem "bundler-audit", require: false

  # Static analysis for security vulnerabilities [https://brakemanscanner.org/]
  gem "brakeman", require: false

  # Omakase Ruby styling [https://github.com/rails/rubocop-rails-omakase/]
  gem "rubocop-rails-omakase", require: false
end

group :development do
  # Use console on exceptions pages [https://github.com/rails/web-console]
  gem "web-console"
end

gem "rails_event_store", "~> 3.0", groups: [:development, :test]
# rails_event_store-rspec was renamed to ruby_event_store-rspec upstream.
# Installed straight from GitHub: the rubygems.org package for v2.0.1 contains a
# .mutant.yml symlink that recent RubyGems refuses to install for security reasons.
gem "ruby_event_store-rspec", git: "https://github.com/RailsEventStore/rails_event_store", tag: "v2.0.1", glob: "ruby_event_store-rspec/*.gemspec", groups: [:development, :test]
gem "ruby_event_store-sidekiq_scheduler"

gem "arkency-command_bus", "~> 0.4.1"

gem "clerk-sdk-ruby", "~> 7.0", require: "clerk"

gem "faraday", "~> 2.14"
gem "faraday-retry", "~> 2.4"

gem "typeid"

gem "dotenv-rails", "~> 3.2"

gem "rspec-rails", "~> 8.0", groups: [:development, :test]
gem "factory_bot_rails", "~> 6.5", groups: [:development, :test]
gem "faker", "~> 3.8", groups: [:development, :test]

gem "capybara", "~> 3.40", group: :test
gem "selenium-webdriver", "~> 4.46", group: :test
gem "cuprite", group: :test
gem "webmock", group: :test
gem "shoulda-matchers", group: :test
gem "simplecov", require: false, group: :test
