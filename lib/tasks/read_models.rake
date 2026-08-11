namespace :read_models do
  desc "Rebuild vote tallies from the event streams"
  task rebuild_vote_tallies: :environment do
    store = Rails.configuration.event_store
    projector = EventVoteTally::Projector.new

    EventVoteTally::Tally.delete_all

    Catalog::Event.find_each do |event|
      store.read.stream("Event$#{event.tid}").each { |fact| projector.call(fact) }
    end

    puts "Rebuilt #{EventVoteTally::Tally.count} tallies."
  end
end
