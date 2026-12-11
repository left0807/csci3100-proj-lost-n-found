class UseCuhkPlacesAsFacilities < ActiveRecord::Migration[8.1]
  def change
    add_column :facilities, :code, :string
    add_column :facilities, :area_en, :string, null: false, default: ""
    add_column :facilities, :area_zh, :string, null: false, default: ""
    add_column :facilities, :name_zh, :string, null: false, default: ""

    remove_index :facilities, :name
    add_index :facilities, [ :area_en, :name ], unique: true
  end
end
