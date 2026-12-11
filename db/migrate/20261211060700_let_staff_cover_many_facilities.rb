class LetStaffCoverManyFacilities < ActiveRecord::Migration[8.1]
  def change
    create_join_table :facilities, :users do |t|
      t.index [:facility_id, :user_id], unique: true
      t.index :user_id
    end
    add_foreign_key :facilities_users, :facilities
    add_foreign_key :facilities_users, :users

    reversible do |dir|
      dir.up do
        execute <<~SQL.squish
          INSERT INTO facilities_users (facility_id, user_id)
          SELECT facility_id, id FROM users WHERE facility_id IS NOT NULL
        SQL
      end
    end

    remove_reference :users, :facility, foreign_key: true
  end
end
