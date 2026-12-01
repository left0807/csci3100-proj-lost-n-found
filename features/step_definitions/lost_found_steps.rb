require_relative "../../spec/support/records"
World(Records)

Given("a staff member of {string}") do |name|
  facility = Facility.find_or_create_by!(name: name)
  email = "staff-#{name.parameterize}@demo.test"
  @staff = User.find_by(email: email) || make_staff(facility, email)
end

When("I am logged in as that staff member") do
  step %(I log in as "#{@staff.email}")
end

When("I log in as {string}") do |email|
  visit new_session_path
  fill_in "Email", with: email
  fill_in "Password", with: "password"
  click_button "Log in"
end

When("I log a found item named {string} with student ID {string}") do |name, student_id|
  visit new_item_path
  fill_in "Description", with: "Black wallet"
  attach_file "Picture", Rails.root.join("db/pixel.png")
  fill_in "Category", with: "Wallet"
  fill_in "Found place", with: "Learning Garden"
  fill_in "Latitude", with: "22.419"
  fill_in "Longitude", with: "114.207"
  fill_in "Name", with: name
  fill_in "Student ID", with: student_id
  fill_in "Storage place", with: "Cage A"
  fill_in "Staff note", with: "Call extension 1234"
  fill_in "Found on", with: Date.current.iso8601
  click_button "Log item"
end

Then("the public page shows {string}") do |text|
  expect(page).to have_content(text)
end

Then("the public page hides {string}") do |text|
  expect(page).to have_no_content(text)
end

Then("the picture does not show the full name or student ID") do
  image = page.find("img.photo")
  expect(image["alt"]).not_to include("Chan Tai Man")
  expect(image["alt"]).not_to include("1155236419")
end
