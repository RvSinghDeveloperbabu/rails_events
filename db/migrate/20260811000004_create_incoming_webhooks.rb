class CreateIncomingWebhooks < ActiveRecord::Migration[8.1]
  def change
    create_table :incoming_webhooks do |t|
      t.string :service, null: false
      t.jsonb :data, null: false
      t.datetime :handled_at
      t.string :result

      t.timestamps
    end

    add_index :incoming_webhooks, :service
  end
end
