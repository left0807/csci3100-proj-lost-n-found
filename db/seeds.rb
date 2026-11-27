return if User.exists?(email: "library.staff@demo.test")

library = Facility.create!(name: "University Library")
sports = Facility.create!(name: "Sports Centre")

User.create!(email: "library.staff@demo.test", password: "password", role: "staff", facility: library, name: "Library Staff")
User.create!(email: "sports.staff@demo.test", password: "password", role: "staff", facility: sports, name: "Sports Staff")
User.create!(email: "student@demo.test", password: "password", role: "student", name: "Ada Student")
