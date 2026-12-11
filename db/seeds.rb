require Rails.root.join("db/cuhk_places")
require Rails.root.join("db/cuhk_coordinates")

# Photos in db/seed_photos are CC0 or public domain, except these Wikimedia Commons
# CC BY-SA files: Folding umbrella 01 (Kritzolina, 4.0), Earbuds (88133)
# (DiwangPingkian, 3.0), Newone Grand spiral notebook A7 (Newone, 4.0),
# TWSBI Eco fountain pen (August Geyler, 4.0), Car Keys (Mpelletier1, 3.0),
# HP Mouse M-U0031-O-1680 (Raimond Spekking, 4.0), Kingston DataTraveler G4
# (Dmitry Makeev, 4.0).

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

{
  "library.staff@demo.test" => "library.staff@cuhk.edu.hk",
  "sports.staff@demo.test" => "sports.staff@cuhk.edu.hk",
  "campus.staff@demo.test" => "campus.staff@cuhk.edu.hk",
  "student@demo.test" => "student@cuhk.edu.hk"
}.each do |old_email, new_email|
  old_user = User.find_by(email: old_email)
  next unless old_user && !User.exists?(email: new_email)

  old_user.update_column(:email, new_email)
end

[
  [ "library.staff@cuhk.edu.hk", "staff", library, "Library Staff" ],
  [ "sports.staff@cuhk.edu.hk", "staff", sports, "Sports Staff" ],
  [ "student@cuhk.edu.hk", "student", nil, "Ada Student" ]
].each do |email, role, facility, name|
  user = User.find_or_initialize_by(email: email)
  if user.new_record?
    user.update!(password: "password", role: role, name: name, facilities: [ facility ].compact)
  elsif facility && user.facilities.none?
    user.facilities = [ facility ]
  end
end

campus_staff = User.find_or_initialize_by(email: "campus.staff@cuhk.edu.hk")
campus_staff.password = "password" if campus_staff.new_record?
campus_staff.update!(role: "staff", name: "Campus Staff", facilities: Facility.where.not(area_en: ""))

library_staff = User.find_by!(email: "library.staff@cuhk.edu.hk")
sports_staff = User.find_by!(email: "sports.staff@cuhk.edu.hk")

def attach_photo(item, filename)
  photo = item.photo
  return if photo.attached? && photo.blob.filename.to_s == filename && photo.service.exist?(photo.key)

  item.photo.attach(
    io: File.open(Rails.root.join("db/seed_photos", filename), "rb"),
    filename: filename,
    content_type: "image/jpeg"
  )
  item.save!
end

wallet = Item.find_by(description: "Black wallet")
unless wallet
  wallet = library.items.new(
    user: library_staff,
    description: "Black wallet",
    category: "Wallet",
    found_place: "Learning Garden",
    owner_name: "Chan Tai Man",
    owner_student_id: "1155000099",
    storage_place: "Cage A",
    staff_note: "Name card inside. Do not publish.",
    found_on: Date.current,
    status: "available"
  )
end
if wallet.persisted? && wallet.owner_name == "Chan Tai Man" && wallet.owner_student_id != "1155000099"
  wallet.update!(owner_student_id: "1155000099")
end
attach_photo(wallet, "wallet.jpg")

bottle = Item.find_by(description: "Blue tumbler") || Item.find_by(description: "Blue water bottle")
if bottle
  bottle.update!(description: "Blue tumbler") if bottle.description != "Blue tumbler"
else
  bottle = sports.items.new(
    user: sports_staff,
    description: "Blue tumbler",
    category: "Bottle",
    found_place: "Court 2",
    storage_place: "Sports desk",
    staff_note: "No name on it.",
    found_on: Date.current,
    status: "available"
  )
end
attach_photo(bottle, "bottle.jpg")

[
  [ "UNIVERSITY LIBRARY", "CENTRAL CAMPUS", "Silver laptop", "Electronics", "3/F reading room", 1, "laptop.jpg" ],
  [ "UNIVERSITY SPORTS CENTRE", "CENTRAL CAMPUS", "Red backpack", "Bag", "Court 1", 2, "backpack.jpg" ],
  [ "BENJAMIN FRANKLIN CENTRE", "CENTRAL CAMPUS", "Library card", "Card", "Canteen", 1, "library-card.jpg", "Student card" ],
  [ "UNIVERSITY SCIENCE CENTRE", "CENTRAL CAMPUS", "Scientific calculator", "Electronics", "Lecture theatre", 3, "calculator.jpg" ],
  [ "HO SIN-HANG ENGINEERING BUILDING", "CENTRAL CAMPUS", "White USB drive", "Electronics", "6/F lab", 4, "usb.jpg", "Black USB drive" ],
  [ "YASUMOTO INTERNATIONAL ACADEMIC PARK", "CHUNG CHI COLLEGE", "White folding umbrella", "Umbrella", "G/F lobby", 2, "umbrella.jpg", "Navy umbrella" ],
  [ "SIR RUN RUN SHAW HALL", "CENTRAL CAMPUS", "Black eyeglasses", "Accessory", "Seat row D", 5, "glasses.jpg", "Glasses in a brown case" ],
  [ "JOHN FULTON CENTRE", "CENTRAL CAMPUS", "White earbuds", "Electronics", "Supermarket", 1, "earbuds.jpg", "White earphones" ],
  [ "WU CHUNG LIBRARY", "UNITED COLLEGE", "Yellow spiral notebook", "Stationery", "1/F", 6, "notebook.jpg", "Blue notebook" ],
  [ "CH'IEN MU LIBRARY", "NEW ASIA COLLEGE", "Clear fountain pen", "Stationery", "Carrel", 2, "pen.jpg", "Black fountain pen" ],
  [ "ELISABETH LUCE MOORE LIBRARY", "CHUNG CHI COLLEGE", "Knitted scarf", "Clothing", "Reading room", 7, "scarf.jpg", "Grey scarf" ],
  [ "SHAW COLLEGE LECTURE THEATRE", "SHAW COLLEGE", "Green thermos", "Bottle", "Back row", 3, "thermos.jpg" ],
  [ "WU YEE SUN COLLEGE WEST BLOCK", "WU YEE SUN COLLEGE", "Keys with a blue tag", "Keys", "Lobby", 1, "keys.jpg", "Key ring with a red tag" ],
  [ "DOROTHY AND TI-HUA KOO BUILDING", "LEE WOO SING COLLEGE", "Grey hooded jacket", "Clothing", "Common room", 4, "jacket.jpg", "Black jacket" ],
  [ "INA HO CHAN UN CHAN BUILDING", "C.W. CHU COLLEGE", "Black power bank", "Electronics", "Canteen", 2, "powerbank.jpg", "Power bank" ],
  [ "CUHK MEDICAL CENTRE", "EASTERN CAMPUS", "Blue folder", "Document", "Main lobby", 8, "folder.jpg" ],
  [ "ENTRANCE PIAZZA OUTSIDE MTR UNIVERSITY STATION", "CHUNG CHI COLLEGE", "Train ticket", "Card", "Bench by the exit", 1, "ticket.jpg", "Transit card" ],
  [ "LEE SHAU KEE BUILDING", "CENTRAL CAMPUS", "Black computer mouse", "Electronics", "LT3", 5, "mouse.jpg", "Computer mouse" ],
  [ "MONG MAN WAI BUILDING", "CENTRAL CAMPUS", "White charger", "Electronics", "2/F corridor", 3, "charger.jpg" ],
  [ "ESTHER LEE BUILDING", "CHUNG CHI COLLEGE", "Black beanie", "Clothing", "Lecture theatre", 6, "beanie.jpg", "Grey beanie" ],
  [ "SCIENCE CENTRE EAST BLOCK", "CENTRAL CAMPUS", "Clear lab goggles", "Accessory", "Bench outside the lab", 2, "goggles.jpg", "Lab goggles" ]
].each do |name, area, description, category, found_place, days_ago, photo, previous|
  item = Item.find_by(description: description) || (previous && Item.find_by(description: previous))
  if item
    item.update!(description: description, category: category) if item.description != description || item.category != category
  else
    item = Facility.find_by!(name: name, area_en: area).items.new(
      user: campus_staff,
      description: description,
      category: category,
      found_place: found_place,
      storage_place: "Lost counter",
      found_on: Date.current - days_ago,
      status: "available"
    )
  end
  attach_photo(item, photo)
end
