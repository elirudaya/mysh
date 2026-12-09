class CreateInvites < ActiveRecord::Migration[8.1]
  def change
    create_table :invites do |t|
      t.references :inviter, null: false,
                   foreign_key: { to_table: :users }

      t.references :invitee,
                   foreign_key: { to_table: :users },
                   index: { unique: true }

      t.string :email
      t.string :token

      t.timestamps
    end

    add_index :invites, :token, unique: true
  end
end
