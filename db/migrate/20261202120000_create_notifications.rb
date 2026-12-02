class CreateNotifications < ActiveRecord::Migration[8.1]
  def change
    create_table :notifications do |t|
      t.references :facility, null: false, foreign_key: true
      t.references :item, null: false, foreign_key: true
      t.text :message, null: false
      t.timestamps
    end
  end
end
