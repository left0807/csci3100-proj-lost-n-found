class CreateActiveStorageFiles < ActiveRecord::Migration[8.1]
  def change
    create_table :active_storage_files do |t|
      t.string :key, null: false
      t.binary :data, null: false
      t.index :key, unique: true
    end
  end
end
