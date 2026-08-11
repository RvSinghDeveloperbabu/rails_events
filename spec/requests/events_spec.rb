require "rails_helper"

RSpec.describe "Events", type: :request do
  describe "GET /events" do
    it "renders the events list with counts" do
      event = create(:catalog_event, title: "Roskilde Festival")
      create(:tally, event_tid: event.tid, upvotes: 3, downvotes: 1)

      get events_path
      expect(response).to have_http_status(:success)
      expect(response.body).to include("Roskilde Festival")
    end

    it "paginates, showing at most 20 events per page" do
      25.times { |n| create(:catalog_event, starts_at: n.days.from_now) }

      get events_path

      expect(response.body.scan('data-testid="upvotes"').count).to eq(20)
      expect(response.body).to include("Next")
      expect(response.body).not_to include("Previous")
    end

    it "shows the remaining events on page 2, with a Previous link and no Next" do
      events = 25.times.map { |n| create(:catalog_event, title: "Event #{n}", starts_at: n.days.from_now) }

      get events_path(page: 2)

      expect(response.body.scan('data-testid="upvotes"').count).to eq(5)
      expect(response.body).to include(events[20].title)
      expect(response.body).not_to include(">#{events[0].title}<")
      expect(response.body).to include("Previous")
      expect(response.body).not_to include("Next")
    end

    it "treats an out-of-range page as empty rather than erroring" do
      create(:catalog_event)

      get events_path(page: 99)

      expect(response).to have_http_status(:success)
      expect(response.body).to include("No events yet.")
    end
  end

  describe "GET /events/:tid" do
    it "renders the event detail page" do
      event = create(:catalog_event, title: "Roskilde Festival")
      get event_path(event.tid)
      expect(response).to have_http_status(:success)
    end
  end
end
