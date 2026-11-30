require "rails_helper"

RSpec.describe Item do
  it "shows initials and a shortened student ID to the public" do
    item = make_item(make_staff(make_facility), owner_name: "Chan Tai Man", owner_student_id: "1155236419")

    expect(item.public_owner_name).to eq("C T M")
    expect(item.public_owner_student_id).to eq("11******19")
  end
end
