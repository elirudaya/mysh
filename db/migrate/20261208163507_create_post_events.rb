class CreatePostEvents < ActiveRecord::Migration[8.1]
  def change
    create_table :post_events do |t|
      t.references :post, null: false, foreign_key: true
      t.references :event, null: false, foreign_key: true

      t.timestamps
    end

    add_index :post_events,
              [ :post_id, :event_id ],
              unique: true
  end
end
