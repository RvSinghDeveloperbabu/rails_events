class VotesController < ApplicationController
  before_action :require_clerk_session!

  def create
    command_bus.call(
      Voting::CastVote.new(
        event_tid: params[:event_tid],
        voter_id: current_voter_id, # from the session, never from params
        direction: vote_params[:direction]
      )
    )
    redirect_back fallback_location: events_path
  rescue RubyEventStore::WrongExpectedEventVersion
    redirect_back fallback_location: events_path, alert: "That vote was already recorded."
  end

  def destroy
    command_bus.call(
      Voting::WithdrawVote.new(event_tid: params[:event_tid], voter_id: current_voter_id)
    )
    redirect_back fallback_location: events_path
  end

  private

  def vote_params
    params.require(:vote).permit(:direction).tap do |p|
      raise ActionController::BadRequest unless %w[up down].include?(p[:direction])
    end
  end
end
