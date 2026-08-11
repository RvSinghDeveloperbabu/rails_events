module Catalog
  class Event < ApplicationRecord
    include HasTypeid

    self.table_name = "catalog_events"

    has_typeid :event

    validates :external_id, presence: true, uniqueness: { case_sensitive: false }
    validates :title, presence: true
    validates :starts_at, presence: true
  end
end
