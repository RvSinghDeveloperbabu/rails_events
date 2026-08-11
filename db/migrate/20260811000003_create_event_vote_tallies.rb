class CreateEventVoteTallies < ActiveRecord::Migration[8.1]
  def change
    create_table :event_vote_tallies do |t|
      t.string :event_tid, null: false
      t.integer :upvotes, null: false, default: 0
      t.integer :downvotes, null: false, default: 0

      t.timestamps
    end

    add_index :event_vote_tallies, :event_tid, unique: true
  end
end
