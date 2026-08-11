class CreateVoteCounts < ActiveRecord::Migration[8.1]
  def change
    create_table :vote_counts do |t|
      t.integer :event_id
      t.integer :votes_up
      t.integer :votes_down

      t.timestamps
    end
    add_index :vote_counts, :event_id
  end
end
