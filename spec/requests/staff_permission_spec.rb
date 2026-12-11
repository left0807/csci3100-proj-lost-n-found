require "rails_helper"

RSpec.describe "Staff permission", type: :request do
  it "denies another facility's staff the private record and staff actions" do
    library = make_facility("University Library")
    sports = make_facility("Sports Centre")
    librarian = make_staff(library, "lib@demo.test")
    coach = make_staff(sports, "sports@demo.test")
    item = make_item(librarian)
    claim = Claim.file!(item:, user: make_student, email: "a@b.co", student_id: "1155000099", evidence: "mine")

    post session_path, params: { email: coach.email, password: "password" }

    get manage_item_path(item)
    expect(response).to have_http_status(:forbidden)
    expect(response.body).not_to include("a@b.co")

    patch collect_item_path(item)
    expect(response).to have_http_status(:forbidden)

    patch approve_item_claim_path(item, claim)
    expect(response).to have_http_status(:forbidden)

    post items_path, params: { item: { facility_id: library.id, description: "stolen" } }
    expect(response).to have_http_status(:forbidden)
    expect(claim.reload.status).to eq("open")
    expect(item.reload.status).to eq("claim_pending")
  end
end
