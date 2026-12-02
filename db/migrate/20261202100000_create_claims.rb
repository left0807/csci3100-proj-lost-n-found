class CreateClaims < ActiveRecord::Migration[8.1]
  def change
    add_column :items, :claim_window_ends_at, :datetime

    create_table :claims do |t|
      t.references :item, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.string :email, null: false
      t.string :student_id, null: false
      t.text :evidence, null: false
      t.string :status, null: false, default: "open"
      t.timestamps
    end
  end
end
