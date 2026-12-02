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

Given("an available item {string} at {string}") do |description, facility_name|
  facility = Facility.find_or_create_by!(name: facility_name)
  staff = make_staff(facility, "staff-#{facility_name.parameterize}@demo.test")
  @item = make_item(staff, description: description)
  @staff = staff
end

Given("a student {string}") do |email|
  @student = make_student(email)
end

When("I search for {string}") do |keyword|
  visit root_path
  fill_in "Keyword", with: keyword
  click_button "Search"
end

When("I claim it with email {string} and student ID {string} and evidence {string}") do |email, student_id, evidence|
  visit item_path(@item)
  fill_in "Email", with: email
  fill_in "Student ID", with: student_id
  fill_in "Evidence", with: evidence
  click_button "Submit claim"
end

Then("the item is {string}") do |label|
  expect(page).to have_content(label)
  expect(@item.reload.label_status).to eq(label)
end

Given("an item with two claims at {string}") do |facility_name|
  facility = Facility.create!(name: facility_name)
  @staff = make_staff(facility, "lib-staff@demo.test")
  @item = make_item(@staff, description: "Red jacket")
  @first = Claim.file!(item: @item, user: make_student("one@demo.test"), email: "one@demo.test", student_id: "1155000001", evidence: "first")
  @second = Claim.file!(item: @item, user: make_student("two@demo.test"), email: "two@demo.test", student_id: "1155000002", evidence: "second")
end

When("I log in as the library staff") do
  step %(I log in as "#{@staff.email}")
end

When("I approve the first claim") do
  visit manage_item_path(@item)
  expect(page).to have_content("one@demo.test")
  expect(page).to have_content("1155000001")
  first(:button, "Approve").click
end

When("I mark the item collected") do
  click_button "Mark collected"
end

Then("the second claim is unsuccessful") do
  expect(@second.reload.status).to eq("unsuccessful")
  expect(@first.reload.status).to eq("approved")
  expect(@item.reload.status).to eq("collected")
end

Then("staff were notified of the further claim") do
  visit notifications_path
  expect(page).to have_content("Further claim")
end

Then("a further claim is rejected") do
  student = make_student("three@demo.test")
  click_button "Log out"
  step %(I log in as "#{student.email}")
  visit item_path(@item)
  expect(page).to have_no_button("Submit claim")
  expect {
    Claim.file!(item: @item, user: student, email: "three@demo.test", student_id: "3", evidence: "late")
  }.to raise_error(Claim::NotAllowed)
end

Then("the claim stores {string} and {string}") do |email, student_id|
  claim = @item.claims.order(:created_at).last
  expect(claim.email).to eq(email)
  expect(claim.student_id).to eq(student_id)
end

When("I open the library item's staff page") do
  visit manage_item_path(@item)
end

When("I try to collect the library item") do
  page.driver.browser.patch(collect_item_path(@item))
end

Then("access is denied") do
  expect(page.status_code).to eq(403)
  expect(page).to have_content("denied")
end

Then("the item is not collected") do
  expect(@item.reload.status).not_to eq("collected")
end

Then("the picture does not show the full name or student ID") do
  image = page.find("img.photo")
  expect(image["alt"]).not_to include("Chan Tai Man")
  expect(image["alt"]).not_to include("1155236419")
end
