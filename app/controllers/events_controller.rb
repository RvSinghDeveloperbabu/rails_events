class EventsController < ApplicationController
  PER_PAGE = 20

  def index
    @page = params[:page].to_i
    @page = 1 if @page < 1
    @total_pages = (Catalog::Event.count.to_f / PER_PAGE).ceil

    @events = Catalog::Event.order(:starts_at).offset((@page - 1) * PER_PAGE).limit(PER_PAGE)
    @tallies = EventVoteTally::Tally.where(event_tid: @events.map(&:tid)).index_by(&:event_tid)
  end

  def show
    @event = Catalog::Event.find_by!(tid: params[:tid])
    @tally = EventVoteTally::Tally.find_by(event_tid: @event.tid)
  end
end
