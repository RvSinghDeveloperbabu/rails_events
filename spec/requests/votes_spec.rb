require "rails_helper"

RSpec.describe "Votes", type: :request do
  let(:event) { create(:catalog_event) }
  let(:store) { Rails.configuration.event_store }

  context "when signed out" do
    before { sign_out }

    it "does not record a vote" do
      expect {
        post event_vote_path(event.tid), params: { vote: { direction: "up" } }
      }.not_to change { store.read.stream("Event$#{event.tid}").count }
    end

    it "redirects to sign-in" do
      post event_vote_path(event.tid), params: { vote: { direction: "up" } }
      expect(response).to have_http_status(:found)
    end
  end

  context "when signed in" do
    before { sign_in_as("user_123") }

    it "records a vote attributed to the session user, not params" do
      post event_vote_path(event.tid), params: { vote: { direction: "up" }, voter_id: "user_999" }

      expect(store.read.stream("Voter$user_999").count).to eq(0)
      expect(store.read.stream("Voter$user_123").count).to eq(1)
    end

    it "rejects an unknown direction" do
      post event_vote_path(event.tid), params: { vote: { direction: "sideways" } }
      expect(response).to have_http_status(:bad_request)
    end

    it "withdraws a vote" do
      post event_vote_path(event.tid), params: { vote: { direction: "up" } }
      delete event_vote_path(event.tid)

      expect(store.read.stream("Event$#{event.tid}").to_a.map(&:class).last).to eq(Voting::VoteWithdrawn)
    end
  end

  describe "GET /events/:event_tid/vote" do
    # Return leg of a Clerk handshake redirect (config/routes.rb).
    it "redirects back to the event instead of 404ing" do
      get event_vote_path(event.tid)
      expect(response).to redirect_to(event_path(event.tid))
    end
  end
end
