require "rails_helper"

RSpec.describe "Voting", type: :system do
  before { driven_by(:cuprite) }

  it "lets a signed-in user like an event and see the count rise" do
    event = create(:catalog_event, title: "Roskilde Festival")
    sign_in_as("user_123")

    visit events_path
    expect(page).to have_content("Roskilde Festival")

    within("#event_#{event.tid}") { click_button "Like" }

    within("#event_#{event.tid}") do
      expect(page).to have_css("[data-testid='upvotes']", text: "1")
    end
  end

  it "lets a signed-in user remove a vote via the real browser button" do
    event = create(:catalog_event, title: "Roskilde Festival")
    sign_in_as("user_123")

    visit events_path
    within("#event_#{event.tid}") { click_button "Like" }
    within("#event_#{event.tid}") do
      expect(page).to have_css("[data-testid='upvotes']", text: "1")
    end

    within("#event_#{event.tid}") { click_button "Remove vote" }

    within("#event_#{event.tid}") do
      expect(page).to have_css("[data-testid='upvotes']", text: "0")
    end
  end

  it "hides the vote buttons from signed-out visitors" do
    create(:catalog_event)
    sign_out
    visit events_path

    expect(page).to have_no_button("Like")
    expect(page).to have_link("Sign in to vote")
  end
end
