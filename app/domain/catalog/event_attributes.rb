module Catalog
  class EventAttributes
    include ActiveModel::Model
    include ActiveModel::Attributes

    attribute :external_id, :string
    attribute :title, :string
    attribute :description, :string
    attribute :starts_at, :datetime
    attribute :image_url, :string
    attribute :venue, :string
    attribute :url, :string

    validates :external_id, presence: true
    validates :title, presence: true
    validates :starts_at, presence: true

    def to_command
      IngestEvent.new(attributes.symbolize_keys)
    end
  end
end
