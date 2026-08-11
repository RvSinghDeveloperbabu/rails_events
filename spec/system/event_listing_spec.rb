require "rails_helper"

RSpec.describe "Event listing", type: :system do
  before { driven_by(:cuprite) }

  it "shows events with title and vote counts" do
    event = create(:catalog_event, title: "Roskilde Festival")
    create(:tally, event_tid: event.tid, upvotes: 2, downvotes: 0)

    visit events_path

    expect(page).to have_content("Roskilde Festival")
    within("#event_#{event.tid}") { expect(page).to have_css("[data-testid='upvotes']", text: "2") }
  end
end
