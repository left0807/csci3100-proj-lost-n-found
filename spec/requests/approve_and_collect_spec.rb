require "rails_helper"

RSpec.describe "Approve and collect", type: :request do
  it "shows a claim filed after another was approved and does not offer Approve" do
    facility = make_facility
    staff = make_staff(facility)
    item = make_item(staff)
    first = Claim.file!(item:, user: make_student("first@demo.test"), email: "first@demo.test", student_id: "1155000001", evidence: "one")
    first.approve!(staff)
    Claim.file!(item:, user: make_student("later@demo.test"), email: "later@demo.test", student_id: "1155000002", evidence: "two")

    post session_path, params: { email: staff.email, password: "password" }
    get manage_item_path(item)

    expect(response.body).to include("later@demo.test")
    expect(response.body).not_to include(">Approve<")
  end

  it "offers Approve on both open claims, and approving one makes the other unsuccessful" do
    facility = make_facility
    staff = make_staff(facility)
    item = make_item(staff)
    first = Claim.file!(item:, user: make_student("one@demo.test"), email: "one@demo.test", student_id: "1155000011", evidence: "one")
    second = Claim.file!(item:, user: make_student("two@demo.test"), email: "two@demo.test", student_id: "1155000022", evidence: "two")

    post session_path, params: { email: staff.email, password: "password" }
    get manage_item_path(item)

    expect(response.body).to include("one@demo.test")
    expect(response.body).to include("two@demo.test")
    expect(response.body.scan(">Approve<").size).to eq(2)

    patch approve_item_claim_path(item, first)
    expect(response).to redirect_to(manage_item_path(item))
    follow_redirect!

    expect(response.body).to include("unsuccessful")
    expect(response.body).to include("two@demo.test")
    expect(response.body).to include("claim pending")
    expect(response.body).not_to include(">Approve<")
    expect(second.reload.status).to eq("unsuccessful")
    expect(first.reload.status).to eq("approved")
    expect(item.reload.status).to eq("claim_pending")
  end

  it "refuses to approve a claim that already succeeded" do
    facility = make_facility
    staff = make_staff(facility)
    item = make_item(staff)
    claim = Claim.file!(item:, user: make_student("owner@demo.test"), email: "owner@demo.test", student_id: "1155000011", evidence: "sticker")
    claim.approve!(staff)
    later = Claim.file!(item:, user: make_student("later@demo.test"), email: "later@demo.test", student_id: "1155000022", evidence: "two")

    post session_path, params: { email: staff.email, password: "password" }
    patch approve_item_claim_path(item, claim)

    expect(response).to redirect_to(manage_item_path(item))
    follow_redirect!
    expect(response.body).to include("only an open claim can be approved")
    expect(response.body).not_to include(">Approve<")
    expect(claim.reload.status).to eq("approved")
    expect(later.reload.status).to eq("open")
  end

  it "refuses approval of a claim filed after another claim succeeded" do
    facility = make_facility
    staff = make_staff(facility)
    item = make_item(staff)
    approved = Claim.file!(item:, user: make_student("one@demo.test"), email: "one@demo.test", student_id: "1155000011", evidence: "one")
    approved.approve!(staff)
    later = Claim.file!(item:, user: make_student("later@demo.test"), email: "later@demo.test", student_id: "1155000022", evidence: "two")

    post session_path, params: { email: staff.email, password: "password" }
    patch approve_item_claim_path(item, later)

    expect(response).to redirect_to(manage_item_path(item))
    follow_redirect!
    expect(response.body).to include("another claim already succeeded")
    expect(response.body).to include("later@demo.test")
    expect(response.body).not_to include(">Approve<")
    expect(later.reload.status).to eq("open")
    expect(approved.reload.status).to eq("approved")
  end

  it "offers Mark collected only after a claim is approved, until the item is collected" do
    facility = make_facility
    staff = make_staff(facility)
    item = make_item(staff)
    claim = Claim.file!(item:, user: make_student, email: "owner@demo.test", student_id: "1155000011", evidence: "sticker")

    post session_path, params: { email: staff.email, password: "password" }
    get manage_item_path(item)
    expect(response.body).not_to include(">Mark collected<")

    patch approve_item_claim_path(item, claim)
    follow_redirect!
    expect(response.body).to include(">Mark collected<")

    patch collect_item_path(item)
    follow_redirect!
    expect(response.body).not_to include(">Mark collected<")
    expect(item.reload.status).to eq("collected")
  end

  it "collects the item and the public page no longer offers a claim" do
    facility = make_facility
    staff = make_staff(facility)
    item = make_item(staff)
    claim = Claim.file!(item:, user: make_student, email: "owner@demo.test", student_id: "1155000011", evidence: "sticker")
    claim.approve!(staff)

    post session_path, params: { email: staff.email, password: "password" }
    patch collect_item_path(item)

    expect(response).to redirect_to(manage_item_path(item))
    follow_redirect!
    expect(response.body).to include("Marked collected")
    expect(response.body).to include("collected")
    expect(item.reload.status).to eq("collected")

    get item_path(item)
    expect(response.body).not_to include("Submit claim")
    expect(response.body).to include("This item has been collected.")
  end

  it "denies staff of another facility the staff record, approval, and collection" do
    library = make_facility("University Library")
    sports = make_facility("Sports Centre")
    librarian = make_staff(library, "lib@demo.test")
    coach = make_staff(sports, "sports@demo.test")
    item = make_item(librarian)
    claim = Claim.file!(item:, user: make_student, email: "a@b.co", student_id: "1155000099", evidence: "mine")

    post session_path, params: { email: coach.email, password: "password" }

    get manage_item_path(item)
    expect(response).to have_http_status(:forbidden)
    expect(response.body).to eq("denied")

    patch approve_item_claim_path(item, claim)
    expect(response).to have_http_status(:forbidden)
    expect(response.body).to eq("denied")

    patch collect_item_path(item)
    expect(response).to have_http_status(:forbidden)
    expect(response.body).to eq("denied")
    expect(claim.reload.status).to eq("open")
    expect(item.reload.status).to eq("claim_pending")
  end

  it "tells the student to collect the item after their claim is approved" do
    facility = make_facility
    staff = make_staff(facility)
    student = make_student
    other = make_student("other@demo.test")
    item = make_item(staff)
    claim = Claim.file!(item:, user: student, email: student.email, student_id: "1155000011", evidence: "sticker")

    post session_path, params: { email: staff.email, password: "password" }
    get notifications_path
    expect(response.body).to include("Claim on item ##{item.id}")
    expect(response.body).not_to include("Please collect")

    patch approve_item_claim_path(item, claim)
    delete session_path

    post session_path, params: { email: student.email, password: "password" }
    get notifications_path
    expect(response.body).to include("Your claim was approved. Please collect item ##{item.id}")
    expect(response.body).to include(item_path(item))
    expect(response.body).not_to include(manage_item_path(item))

    delete session_path
    post session_path, params: { email: other.email, password: "password" }
    get notifications_path
    expect(response.body).to include("No notices.")
    expect(response.body).not_to include("Please collect")
  end

  it "shows a further-claim notice to staff who cover the facility" do
    facility = make_facility
    staff = make_staff(facility)
    item = make_item(staff)
    Claim.file!(item:, user: make_student("one@demo.test"), email: "one@demo.test", student_id: "1155000011", evidence: "one")
    Claim.file!(item:, user: make_student("two@demo.test"), email: "two@demo.test", student_id: "1155000022", evidence: "two")

    post session_path, params: { email: staff.email, password: "password" }
    get notifications_path

    expect(response.body).to include("Claim on item ##{item.id}")
    expect(response.body).to include("Further claim")
  end
end
