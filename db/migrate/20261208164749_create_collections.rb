class CreateCollections < ActiveRecord::Migration[8.1]
  def change
    create_table :collections do |t|
      t.references :user, null: false, foreign_key: true
      t.string :title, null: false
      t.text :description
      t.string :collection_type, null: false, default: "custom"

      t.timestamps
    end

    add_index :collections, :user_id,
              unique: true,
              where: "collection_type = 'saved'",
              name: "index_collections_on_user_id_for_saved"
  end
end
