require "rails_helper"

RSpec.describe Billetto::EventMapper do
  let(:payload) do
    {
      "id" => "evt_001",
      "title" => "  Roskilde Festival  ",
      "description" => "A festival",
      "startdate" => "2026-06-27T12:00:00Z",
      "image_link" => "https://example.com/img.jpg",
      "location" => { "location_name" => "Roskilde Festival Grounds, 4000 Roskilde" },
      "url" => "https://billetto.dk/e/evt_001"
    }
  end

  it "maps a vendor payload into validated event attributes" do
    attributes = described_class.call(payload)

    expect(attributes).to be_valid
    expect(attributes.external_id).to eq("evt_001")
    expect(attributes.title).to eq("Roskilde Festival")
    expect(attributes.image_url).to eq("https://example.com/img.jpg")
    expect(attributes.venue).to eq("Roskilde Festival Grounds, 4000 Roskilde")
  end

  it "handles a null location (online event) without raising" do
    payload["location"] = nil

    attributes = described_class.call(payload)

    expect(attributes).to be_valid
    expect(attributes.venue).to be_nil
  end

  it "raises MalformedPayload when a required field is missing" do
    payload.delete("title")
    expect { described_class.call(payload) }.to raise_error(Billetto::MalformedPayload)
  end

  it "raises MalformedPayload when startdate is not a parseable time" do
    payload["startdate"] = "not-a-date"
    expect { described_class.call(payload) }.to raise_error(Billetto::MalformedPayload)
  end
end
