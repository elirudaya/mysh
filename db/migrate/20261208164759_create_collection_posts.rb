class CreateCollectionPosts < ActiveRecord::Migration[8.1]
  def change
    create_table :collection_posts do |t|
      t.references :collection, null: false, foreign_key: true
      t.references :post, null: false, foreign_key: true

      t.timestamps
    end

    add_index :collection_posts,
              [ :collection_id, :post_id ],
              unique: true
  end
end
