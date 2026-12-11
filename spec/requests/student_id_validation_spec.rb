require "rails_helper"

RSpec.describe "Student ID validation", type: :request do
  let(:facility) { make_facility }
  let(:staff) { make_staff(facility) }
  let(:student) { make_student }
  let(:photo) { Rack::Test::UploadedFile.new(Rails.root.join("db/pixel.png"), "image/png") }

  it "rejects non-10-digit or non-integer student IDs when submitting a claim" do
    item = make_item(staff)
    post session_path, params: { email: student.email, password: "password" }

    %w[abc 115500009 11550000999 -115500009 11550000.9].each do |invalid_id|
      expect {
        post item_claims_path(item), params: {
          claim: { email: student.email, student_id: invalid_id, evidence: "blue sticker" }
        }
      }.not_to change(Claim, :count)

      expect(response).to redirect_to(item_path(item))
      follow_redirect!
      expect(response.body).to include("Student ID must be a 10-digit integer")
    end

    expect {
      post item_claims_path(item), params: {
        claim: { email: student.email, student_id: "1155000099", evidence: "blue sticker" }
      }
    }.to change(Claim, :count).by(1)

    expect(response).to redirect_to(item_path(item))
    follow_redirect!
    expect(response.body).to include("Claim submitted")
  end

  it "rejects invalid owner student IDs when logging a found item and allows blank or 10-digit integers" do
    post session_path, params: { email: staff.email, password: "password" }
    base_params = {
      facility_id: facility.id,
      description: "Black wallet",
      photo: photo,
      category: "Wallet",
      found_place: "2/F",
      found_on: Date.current.iso8601
    }

    %w[abc 115500009 11550000999 -115500009].each do |invalid_id|
      expect {
        post items_path, params: { item: base_params.merge(owner_student_id: invalid_id) }
      }.not_to change(Item, :count)

      expect(response).to have_http_status(422)
      expect(response.body).to include("Student ID must be a 10-digit integer")
    end

    expect {
      post items_path, params: { item: base_params.merge(owner_student_id: "") }
    }.to change(Item, :count).by(1)
    expect(response).to redirect_to(item_path(Item.last))

    expect {
      post items_path, params: { item: base_params.merge(owner_student_id: "1155000099") }
    }.to change(Item, :count).by(1)
    expect(Item.last.owner_student_id).to eq("1155000099")
  end
end
