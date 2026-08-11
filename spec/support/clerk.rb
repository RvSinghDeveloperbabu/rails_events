# Stubs the `clerk` helper instead of driving Clerk's real hosted UI.
module ClerkTestHelpers
  # Mirrors the real Clerk user shape: email_addresses is an array, with
  # primary_email_address_id pointing at the primary one.
  FakeEmailAddress = Struct.new(:id, :email_address)
  FakeUser = Struct.new(:id, :first_name, :email_addresses, :primary_email_address_id)
  class FakeClerk
    attr_reader :session, :user

    def initialize(user_id)
      return unless user_id

      email = FakeEmailAddress.new("idn_#{user_id}", "#{user_id}@example.com")
      @user = FakeUser.new(user_id, "Test", [ email ], email.id)
      # clerk.session is a raw JWT claims hash in the real gem - see
      # Clerk::Proxy#session.
      @session = { "sid" => "sess_#{user_id}" }
    end

    def sign_in_url
      "/sign-in"
    end

    def sign_out_url
      "/sign-out"
    end

    def organization
      nil
    end
  end

  def sign_in_as(user_id)
    allow_any_instance_of(ApplicationController).to receive(:clerk).and_return(FakeClerk.new(user_id))
  end

  def sign_out
    allow_any_instance_of(ApplicationController).to receive(:clerk).and_return(FakeClerk.new(nil))
  end
end

RSpec.configure do |c|
  c.include ClerkTestHelpers
  # Default to signed-out; specs that need a session call sign_in_as.
  c.before { sign_out }
end
