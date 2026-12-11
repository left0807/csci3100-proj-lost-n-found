class MoveCoordinatesToFacilities < ActiveRecord::Migration[8.1]
  def up
    add_column :facilities, :latitude, :decimal, precision: 10, scale: 6
    add_column :facilities, :longitude, :decimal, precision: 10, scale: 6

    execute <<~SQL
      UPDATE facilities AS f
      SET latitude = i.latitude, longitude = i.longitude
      FROM (
        SELECT DISTINCT ON (facility_id) facility_id, latitude, longitude
        FROM items
        ORDER BY facility_id, id
      ) AS i
      WHERE f.id = i.facility_id
    SQL

    remove_column :items, :latitude
    remove_column :items, :longitude
  end

  def down
    add_column :items, :latitude, :decimal, precision: 10, scale: 6
    add_column :items, :longitude, :decimal, precision: 10, scale: 6

    execute <<~SQL
      UPDATE items
      SET latitude = facilities.latitude, longitude = facilities.longitude
      FROM facilities
      WHERE items.facility_id = facilities.id
    SQL

    change_column_null :items, :latitude, false, 0
    change_column_null :items, :longitude, false, 0
    remove_column :facilities, :latitude
    remove_column :facilities, :longitude
  end
end
