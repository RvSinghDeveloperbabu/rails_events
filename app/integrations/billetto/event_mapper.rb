module Billetto
  # Translates the vendor payload into our own language - the domain never
  # sees a Billetto-shaped hash, only a validated Catalog::EventAttributes.
  class EventMapper
    def self.call(payload)
      attrs = payload.with_indifferent_access

      starts_at = Time.zone.parse(attrs[:startdate].to_s)
      raise MalformedPayload, "unparseable startdate: #{attrs[:startdate].inspect}" if starts_at.nil?

      Catalog::EventAttributes.new(
        external_id: attrs.fetch(:id).to_s,
        title: attrs.fetch(:title).to_s.strip,
        description: attrs[:description].to_s.truncate(2000),
        starts_at: starts_at,
        image_url: attrs[:image_link],
        venue: attrs[:location]&.dig(:location_name),
        url: attrs[:url]
      )
    rescue KeyError, TypeError, ArgumentError => e
      raise MalformedPayload, "unusable Billetto event: #{e.message}"
    end
  end
end
