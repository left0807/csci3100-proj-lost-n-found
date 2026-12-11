require "rails_helper"

RSpec.describe Item do
  it "shows initials and a shortened student ID to the public" do
    item = make_item(make_staff(make_facility), owner_name: "Chan Tai Man", owner_student_id: "1155000099")

    expect(item.public_owner_name).to eq("C T M")
    expect(item.public_owner_student_id).to eq("11******99")
  end

  it "validates optional owner student ID as a 10-digit integer" do
    staff = make_staff(make_facility)
    expect(make_item(staff, owner_student_id: "")).to be_valid
    expect(make_item(staff, owner_student_id: " 1155000099 ").owner_student_id).to eq("1155000099")

    %w[abc 115500009 11550000999 -115500009 11550000.9].each do |invalid_id|
      item = make_item(staff)
      item.owner_student_id = invalid_id
      expect(item).not_to be_valid
      expect(item.errors.full_messages).to include("Student ID must be a 10-digit integer")
    end
  end

  it "filters by keyword, facility, category, and status" do
    library = make_facility("University Library")
    sports = make_facility("Sports Centre")
    librarian = make_staff(library, "lib2@demo.test")
    coach = make_staff(sports, "sports2@demo.test")
    wallet = make_item(librarian, description: "Black wallet", category: "Wallet")
    make_item(coach, description: "Blue bottle", category: "Bottle", status: "collected")

    expect(Item.filter(keyword: "wallet").map(&:id)).to eq([wallet.id])
    expect(Item.filter(facility_id: sports.id).map(&:category)).to eq(["Bottle"])
    expect(Item.filter(category: "Wallet").map(&:id)).to eq([wallet.id])
    expect(Item.filter(status: "collected").map(&:description)).to eq(["Blue bottle"])
  end
end
