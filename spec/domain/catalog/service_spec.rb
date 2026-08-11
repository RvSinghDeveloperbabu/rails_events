require "rails_helper"

RSpec.describe Catalog::Service do
  let(:store) { Rails.configuration.event_store }
  let(:command_bus) { Rails.configuration.command_bus }
  let(:command) do
    Catalog::IngestEvent.new(
      external_id: "billetto_1",
      title: "Roskilde Festival",
      description: "Music festival",
      starts_at: 1.week.from_now,
      image_url: "https://example.com/img.jpg",
      venue: "Roskilde",
      url: "https://billetto.com/1"
    )
  end

  it "creates the event and publishes EventIngested" do
    expect { command_bus.call(command) }.to change(Catalog::Event, :count).by(1)

    event = Catalog::Event.find_by!(external_id: "billetto_1")
    expect(store.read.stream("Event$#{event.tid}").to_a)
      .to contain_exactly(an_instance_of(Catalog::EventIngested))
  end

  it "is idempotent on external_id" do
    2.times { command_bus.call(command) }
    expect(Catalog::Event.count).to eq(1)
  end

  it "publishes EventDetailsChanged when re-ingesting a changed event" do
    command_bus.call(command)
    changed = Catalog::IngestEvent.new(command.attributes.symbolize_keys.merge(title: "New Title"))
    command_bus.call(changed)

    event = Catalog::Event.find_by!(external_id: "billetto_1")
    expect(store.read.stream("Event$#{event.tid}").to_a.map(&:class))
      .to include(Catalog::EventDetailsChanged)
  end
end
