class ConvertCollectionPostsToCollectionItems < ActiveRecord::Migration[8.1]
  def up
    create_table :collection_items do |t|
      t.references :collection, null: false, foreign_key: true
      t.references :collectable, polymorphic: true, null: false

      t.timestamps
    end

    add_index :collection_items,
              [ :collection_id, :collectable_type, :collectable_id ],
              unique: true,
              name: "index_collection_items_unique"

    execute <<~SQL
      INSERT INTO collection_items
        (collection_id, collectable_type, collectable_id, created_at, updated_at)
      SELECT collection_id, 'Post', post_id, created_at, updated_at
      FROM collection_posts
    SQL

    drop_table :collection_posts
  end

  def down
    raise ActiveRecord::IrreversibleMigration
  end
end
