# Own Zeitwerk autoload root (like app/models) - top-level, not ReadModels::.
module EventVoteTally
  def self.subscriptions
    Projector.subscriptions
  end
end
