require "rails_helper"

RSpec.describe "Webhooks::Clerk", type: :request do
  let(:payload) do
    {
      type: "user.created",
      data: {
        id: "user_abc",
        email_addresses: [ { email_address: "abc@example.com" } ],
        first_name: "Ada",
        last_name: "Lovelace"
      }
    }.to_json
  end

  before do
    allow(ClerkIdentity::WebhookVerifier).to receive(:call).and_return(true)
  end

  it "stores the payload, enqueues processing, and registers the user" do
    expect {
      post "/webhooks/clerk", params: payload, headers: { "Content-Type" => "application/json" }
    }.to change(IncomingWebhook, :count).by(1)

    expect(response).to have_http_status(:ok)
    expect(User.find_by(clerk_user_id: "user_abc")).to be_present
  end

  it "rejects a request with an invalid signature" do
    allow(ClerkIdentity::WebhookVerifier).to receive(:call).and_return(false)

    post "/webhooks/clerk", params: payload, headers: { "Content-Type" => "application/json" }
    expect(response).to have_http_status(:unauthorized)
  end
end
