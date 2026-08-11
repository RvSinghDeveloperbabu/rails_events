namespace :catalog do
  desc "Import public events from Billetto"
  task ingest: :environment do
    Billetto::ImportEvents.new.call
    puts "Ingested #{Catalog::Event.count} events."
  end
end
