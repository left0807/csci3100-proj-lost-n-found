class CreatePlaces < ActiveRecord::Migration[8.1]
  def change
    create_table :places do |t|
      t.string :code
      t.string :area_zh, null: false
      t.string :area_en, null: false
      t.string :name_zh, null: false, default: ""
      t.string :name_en, null: false
      t.timestamps
    end
    add_index :places, :code, unique: true
  end
end
