# Superseded by catalog_events (see CreateCatalogEvents) and
# event_vote_tallies (see CreateEventVoteTallies).
class DropLegacyEventsAndVoteCounts < ActiveRecord::Migration[8.1]
  def change
    drop_table :vote_counts do |t|
      t.integer :event_id
      t.integer :votes_up
      t.integer :votes_down
      t.timestamps
    end

    drop_table :events do |t|
      t.string :billetto_id
      t.text :description
      t.datetime :starts_at
      t.string :title
      t.timestamps
      t.index [ :billetto_id ], unique: true
    end
  end
end
