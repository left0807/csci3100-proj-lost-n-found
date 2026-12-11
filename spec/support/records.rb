module Records
  def make_facility(name = "University Library", **attrs)
    Facility.create!({ name: name, latitude: 22.419, longitude: 114.207 }.merge(attrs))
  end

  def make_staff(facility, email = "staff@demo.test")
    User.create!(email: email, password: "password", role: "staff", facilities: [ facility ], name: "Staff")
  end

  def make_student(email = "student@demo.test")
    User.create!(email: email, password: "password", role: "student", name: "Student")
  end

  def make_item(staff, **attrs)
    item = Item.new({
      facility: staff.facilities.first,
      user: staff,
      description: "Blue bottle",
      category: "Bottle",
      found_place: "2/F",
      storage_place: "Cage A",
      staff_note: "private note",
      found_on: Date.current,
      status: "available"
    }.merge(attrs))
    item.photo.attach(io: File.open(Rails.root.join("db/pixel.png")), filename: "pixel.png", content_type: "image/png")
    item.save!
    item
  end
end
