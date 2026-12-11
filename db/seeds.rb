require Rails.root.join("db/cuhk_places")
require Rails.root.join("db/cuhk_coordinates")

png = Rails.root.join("db/pixel.png")

# One boot at a time. Vercel starts a container per request, and two seeds insert the same place.
ActiveRecord::Base.connection.execute("DO $$ BEGIN PERFORM pg_advisory_lock(31003100); END $$")

if Facility.where.not(area_en: "").count != CUHK_PLACES.size
  CUHK_PLACES.each do |row|
    facility = Facility.find_or_initialize_by(area_en: row[:area_en], name: row[:name_en])
    facility.update!(code: row[:code].presence, area_zh: row[:area_zh], name_zh: row[:name_zh].to_s)
  end
end

CUHK_PLACES.each do |row|
  facility = Facility.find_by!(name: row[:name_en], area_en: row[:area_en])
  latitude, longitude = CUHK_COORDINATES.fetch([ row[:code], row[:name_en] ])
  next if facility.latitude.to_f.round(6) == latitude && facility.longitude.to_f.round(6) == longitude

  facility.update!(latitude: latitude, longitude: longitude)
end

library = Facility.find_by!(name: "UNIVERSITY LIBRARY", area_en: "CENTRAL CAMPUS")
sports = Facility.find_by!(name: "UNIVERSITY SPORTS CENTRE", area_en: "CENTRAL CAMPUS")

{
  "University Library" => library,
  "Sports Centre" => sports
}.each do |old_name, current|
  old = Facility.find_by(name: old_name, area_en: "")
  next unless old

  Item.where(facility_id: old.id).update_all(facility_id: current.id)
  Notification.where(facility_id: old.id).update_all(facility_id: current.id)
  old.users.clear
  old.destroy!
end

[
  [ "library.staff@demo.test", "staff", library, "Library Staff" ],
  [ "sports.staff@demo.test", "staff", sports, "Sports Staff" ],
  [ "student@demo.test", "student", nil, "Ada Student" ]
].each do |email, role, facility, name|
  user = User.find_or_initialize_by(email: email)
  if user.new_record?
    user.update!(password: "password", role: role, name: name, facilities: [ facility ].compact)
  elsif facility && user.facilities.none?
    user.facilities = [ facility ]
  end
end

campus_staff = User.find_or_initialize_by(email: "campus.staff@demo.test")
campus_staff.password = "password" if campus_staff.new_record?
campus_staff.update!(role: "staff", name: "Campus Staff", facilities: Facility.where.not(area_en: ""))

library_staff = User.find_by!(email: "library.staff@demo.test")
sports_staff = User.find_by!(email: "sports.staff@demo.test")

def attach_photo(item, png)
  item.photo.attach(io: File.open(png), filename: "pixel.png", content_type: "image/png")
  item.save!
end

unless Item.exists?(description: "Black wallet")
  wallet = library.items.new(
    user: library_staff,
    description: "Black wallet",
    category: "Wallet",
    found_place: "Learning Garden",
    owner_name: "Chan Tai Man",
    owner_student_id: "1155236419",
    storage_place: "Cage A",
    staff_note: "Name card inside. Do not publish.",
    found_on: Date.current,
    status: "available"
  )
  attach_photo(wallet, png)
end

unless Item.exists?(description: "Blue water bottle")
  bottle = sports.items.new(
    user: sports_staff,
    description: "Blue water bottle",
    category: "Bottle",
    found_place: "Court 2",
    storage_place: "Sports desk",
    staff_note: "No name on it.",
    found_on: Date.current,
    status: "available"
  )
  attach_photo(bottle, png)
end

if Place.count != CUHK_PLACES.size
  CUHK_PLACES.each do |row|
    code = row[:code].presence
    place = if code
      Place.find_or_initialize_by(code: code)
    else
      Place.find_or_initialize_by(name_en: row[:name_en], area_en: row[:area_en])
    end
    place.update!(row.merge(code: code))
  end
end
