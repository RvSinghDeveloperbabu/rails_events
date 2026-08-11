Rails.application.config.to_prepare do
  ObjectRepository.register(:event, Catalog::Event)
end
