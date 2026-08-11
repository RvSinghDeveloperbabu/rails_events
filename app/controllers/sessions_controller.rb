class SessionsController < ApplicationController
  # clerk.session is the raw JWT claims hash (see Clerk::Proxy#session),
  # not a Session model - the session id is under the "sid" claim.
  def destroy
    Clerk::SDK.new.sessions.revoke(session_id: clerk.session["sid"]) if clerk.session
    head :no_content
  end
end
