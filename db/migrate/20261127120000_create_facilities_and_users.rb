class CreateFacilitiesAndUsers < ActiveRecord::Migration[8.1]
  def change
    create_table :facilities do |t|
      t.string :name, null: false
      t.timestamps
    end
    add_index :facilities, :name, unique: true

    create_table :users do |t|
      t.string :email, null: false
      t.string :password_digest, null: false
      t.string :role, null: false
      t.string :name
      t.references :facility, foreign_key: true
      t.timestamps
    end
    add_index :users, :email, unique: true
  end
end
