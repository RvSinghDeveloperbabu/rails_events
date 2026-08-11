module Catalog
  class Service
    include Command::Handler

    handles IngestEvent, :ingest_event

    private

    def ingest_event(cmd)
      event = Event.find_or_initialize_by(external_id: cmd.external_id)
      new_record = event.new_record?
      changed = new_record ? {} : diff(event, cmd)

      event.assign_attributes(
        title: cmd.title,
        description: cmd.description,
        starts_at: cmd.starts_at,
        image_url: cmd.image_url,
        venue: cmd.venue,
        url: cmd.url
      )
      event.save!

      if new_record
        event_store.publish(
          EventIngested.strict(data: {
            tid: event.tid, external_id: event.external_id,
            title: event.title, starts_at: event.starts_at
          })
        )
      elsif changed.any?
        event_store.publish(EventDetailsChanged.strict(data: { tid: event.tid, changed: changed }))
      end

      event
    end

    def diff(event, cmd)
      %i[title description starts_at image_url venue url].each_with_object({}) do |attr, result|
        before = event.public_send(attr)
        after = cmd.public_send(attr)
        result[attr.to_s] = { "from" => before.to_s, "to" => after.to_s } if before.to_s != after.to_s
      end
    end
  end
end
