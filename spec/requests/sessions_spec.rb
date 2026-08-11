require "rails_helper"

RSpec.describe "Sessions", type: :request do
  describe "DELETE /sign_out" do
    it "revokes the session on Clerk's backend" do
      sign_in_as("user_123")
      sessions = instance_double(Clerk::Sessions)
      allow(Clerk::SDK).to receive(:new).and_return(instance_double(Clerk::SDK, sessions: sessions))
      expect(sessions).to receive(:revoke).with(session_id: "sess_user_123")

      delete sign_out_path

      expect(response).to have_http_status(:no_content)
    end

    it "does nothing when already signed out" do
      expect(Clerk::SDK).not_to receive(:new)

      delete sign_out_path

      expect(response).to have_http_status(:no_content)
    end
  end
end
