require "sidekiq/testing"

RSpec.configure do |config|
  config.before(:each) { Sidekiq::Testing.inline! }
end
