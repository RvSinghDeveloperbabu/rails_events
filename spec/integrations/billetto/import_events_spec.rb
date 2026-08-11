require "rails_helper"

RSpec.describe Billetto::ImportEvents do
  it "dispatches one IngestEvent command per event in the fixture" do
    expect { described_class.new.call }.to change(Catalog::Event, :count).by(3)
  end

  it "does not duplicate events when ingestion runs twice" do
    expect { 2.times { described_class.new.call } }.to change(Catalog::Event, :count).by(3)
  end
end
