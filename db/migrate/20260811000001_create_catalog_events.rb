class CreateCatalogEvents < ActiveRecord::Migration[8.1]
  def change
    create_table :catalog_events do |t|
      t.string :tid, null: false
      t.string :external_id, null: false
      t.string :title, null: false
      t.text :description
      t.datetime :starts_at, null: false
      t.string :image_url
      t.string :venue
      t.string :url

      t.timestamps
    end

    add_index :catalog_events, :tid, unique: true
    add_index :catalog_events, :external_id, unique: true
    add_index :catalog_events, :starts_at
  end
end
