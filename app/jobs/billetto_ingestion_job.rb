class BillettoIngestionJob
  include Sidekiq::Job

  sidekiq_options queue: "default", retry: 5

  def perform
    Billetto::ImportEvents.new.call
  end
end
