require "rails_helper"

RSpec.describe Billetto::Adapter do
  subject(:adapter) { described_class.new(api_key: "the-key", api_secret: "the-secret") }

  it "hits the real API host and path, authenticating with Api-Keypair key:secret (not Authorization: Bearer)" do
    stub_request(:get, "https://billetto.dk/api/v3/public/events")
      .with(headers: { "Api-Keypair" => "the-key:the-secret" }, query: { "limit" => "100" })
      .to_return(status: 200, body: { data: [] }.to_json, headers: { "Content-Type" => "application/json" })

    adapter.public_events

    expect(WebMock).to have_requested(:get, "https://billetto.dk/api/v3/public/events")
      .with(headers: { "Api-Keypair" => "the-key:the-secret" }, query: { "limit" => "100" })
  end

  it "raises Unauthorized on 401 instead of leaking a Faraday error" do
    stub_request(:get, /billetto\.dk/).to_return(status: 401)
    expect { adapter.public_events }.to raise_error(Billetto::Unauthorized)
  end

  it "raises RateLimited on 429" do
    stub_request(:get, /billetto\.dk/).to_return(status: 429)
    expect { adapter.public_events }.to raise_error(Billetto::RateLimited)
  end

  it "converts a timeout into a domain error" do
    stub_request(:get, /billetto\.dk/).to_timeout
    expect { adapter.public_events }.to raise_error(Billetto::TransportError)
  end

  it "returns the events array on success" do
    stub_request(:get, /billetto\.dk/).to_return(
      status: 200,
      body: { data: [ { id: 1 } ] }.to_json,
      headers: { "Content-Type" => "application/json" }
    )
    expect(adapter.public_events).to eq([ { "id" => 1 } ])
  end
end
