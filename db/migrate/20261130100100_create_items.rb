class CreateItems < ActiveRecord::Migration[8.1]
  def change
    create_table :items do |t|
      t.references :facility, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.text :description, null: false
      t.string :category, null: false
      t.string :found_place, null: false
      t.decimal :latitude, precision: 10, scale: 6, null: false
      t.decimal :longitude, precision: 10, scale: 6, null: false
      t.string :owner_name
      t.string :owner_student_id
      t.string :storage_place
      t.text :staff_note
      t.string :status, null: false, default: "available"
      t.date :found_on, null: false
      t.timestamps
    end
  end
end
