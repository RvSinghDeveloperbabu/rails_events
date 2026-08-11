require "rails_helper"

RSpec.describe Catalog::Event, type: :model do
  subject { build(:catalog_event) }

  it { is_expected.to validate_presence_of(:title) }
  it { is_expected.to validate_presence_of(:starts_at) }
  it { is_expected.to validate_uniqueness_of(:external_id).case_insensitive }

  it "assigns a typed id on create" do
    expect(create(:catalog_event).tid).to start_with("event_")
  end
end
