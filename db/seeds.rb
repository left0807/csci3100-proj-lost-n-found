require Rails.root.join("db/cuhk_places")

png = Rails.root.join("db/pixel.png")

# One boot at a time. Vercel starts a container per request, and two seeds insert the same place.
ActiveRecord::Base.connection.execute("DO $$ BEGIN PERFORM pg_advisory_lock(31003100); END $$")

library = Facility.find_or_create_by!(name: "University Library")
sports = Facility.find_or_create_by!(name: "Sports Centre")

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
    latitude: 22.419722,
    longitude: 114.206944,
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
    latitude: 22.417800,
    longitude: 114.210200,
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
