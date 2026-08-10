class CreateEvents < ActiveRecord::Migration[8.1]
  def change
    create_table :events do |t|
      t.string :title
      t.text :description
      t.datetime :starts_at
      t.string :billetto_id

      t.timestamps
    end
    add_index :events, :billetto_id, unique: true
  end
end
