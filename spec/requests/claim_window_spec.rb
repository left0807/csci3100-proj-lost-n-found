require "rails_helper"

RSpec.describe "Claim window", type: :request do
  include ActiveSupport::Testing::TimeHelpers

  it "lets covering staff set a future end on an unnamed item and refuses a claim after that time" do
    facility = make_facility
    staff = make_staff(facility)
    student = make_student
    item = make_item(staff)

    post session_path, params: { email: staff.email, password: "password" }
    patch end_window_item_path(item), params: { claim_window_ends_at: "2099-06-15T09:30" }

    expect(response).to redirect_to(manage_item_path(item))
    follow_redirect!
    expect(response.body).to include("Claim window updated")
    expect(response.body).to include("2099-06-15 09:30:00 +0800")
    expect(item.reload.claim_window_ends_at).to eq(Time.zone.local(2099, 6, 15, 9, 30))

    travel_to(Time.zone.local(2099, 6, 15, 9, 31)) do
      post session_path, params: { email: student.email, password: "password" }
      post item_claims_path(item), params: {
        claim: { email: student.email, student_id: "1155000001", evidence: "blue sticker" }
      }
      expect(response).to redirect_to(item_path(item))
      follow_redirect!
      expect(response.body).to include("this item cannot be claimed")
    end
  end

  it "lets covering staff clear the end so the staff record shows the window as open" do
    facility = make_facility
    staff = make_staff(facility)
    item = make_item(staff, claim_window_ends_at: Time.zone.local(2099, 6, 15, 9, 30))

    post session_path, params: { email: staff.email, password: "password" }
    patch end_window_item_path(item), params: { claim_window_ends_at: "" }

    expect(response).to redirect_to(manage_item_path(item))
    follow_redirect!
    expect(response.body).to include("Claim window updated")
    expect(response.body).to include("open")
    expect(response.body).not_to include("2099-06-15")
    expect(item.reload.claim_window_ends_at).to be_nil
  end

  it "lets covering staff end the window now on a named item so the public page no longer offers a claim" do
    facility = make_facility
    staff = make_staff(facility)
    item = make_item(staff, owner_name: "Chan Tai Man")

    post session_path, params: { email: staff.email, password: "password" }
    travel_to(Time.zone.local(2099, 6, 15, 9, 30)) do
      patch end_window_item_path(item), params: { end_now: "1" }

      expect(response).to redirect_to(manage_item_path(item))
      follow_redirect!
      expect(response.body).to include("Claim window updated")
      expect(response.body).to include("2099-06-15 09:30:00 +0800")
      expect(item.reload.claim_window_ends_at).to eq(Time.zone.local(2099, 6, 15, 9, 30))

      get item_path(item)
      expect(response.body).not_to include("Submit claim")
      expect(response.body).to include("The claim window has ended.")
    end
  end

  it "refuses to end the window now when the item has no owner name and leaves the window unchanged" do
    facility = make_facility
    staff = make_staff(facility)
    item = make_item(staff, claim_window_ends_at: Time.zone.local(2099, 7, 1, 12, 0))

    post session_path, params: { email: staff.email, password: "password" }
    patch end_window_item_path(item), params: { end_now: "1" }

    expect(response).to redirect_to(manage_item_path(item))
    follow_redirect!
    expect(response.body).to include("only an item with a name can end the window at once")
    expect(response.body).to include("2099-07-01 12:00:00 +0800")
    expect(item.reload.claim_window_ends_at).to eq(Time.zone.local(2099, 7, 1, 12, 0))

    get item_path(item)
    expect(response.body).to include("Submit claim")
  end

  it "denies staff of another facility and leaves the window unchanged" do
    library = make_facility("University Library")
    sports = make_facility("Sports Centre")
    librarian = make_staff(library, "lib@demo.test")
    coach = make_staff(sports, "sports@demo.test")
    item = make_item(librarian, claim_window_ends_at: Time.zone.local(2099, 6, 15, 9, 30))

    post session_path, params: { email: coach.email, password: "password" }
    patch end_window_item_path(item), params: { claim_window_ends_at: "2099-08-01T08:00" }

    expect(response).to have_http_status(:forbidden)
    expect(response.body).to eq("denied")

    post session_path, params: { email: librarian.email, password: "password" }
    get manage_item_path(item)
    expect(response.body).to include("2099-06-15 09:30:00 +0800")
    expect(response.body).not_to include("2099-08-01")
    expect(item.reload.claim_window_ends_at).to eq(Time.zone.local(2099, 6, 15, 9, 30))
  end
end
