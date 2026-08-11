require "capybara/cuprite"

# Headless Chrome can't resolve Capybara's default hostname - pin to loopback.
# Don't also set Capybara.app_host, or it drops the dynamically bound port.
Capybara.server_host = "127.0.0.1"

Capybara.register_driver(:cuprite) do |app|
  Capybara::Cuprite::Driver.new(app, window_size: [ 1200, 800 ], js_errors: true)
end

Capybara.default_driver = :cuprite
Capybara.javascript_driver = :cuprite
