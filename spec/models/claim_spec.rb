require "rails_helper"

RSpec.describe Claim do
  let(:facility) { make_facility }
  let(:staff) { make_staff(facility) }
  let(:student) { make_student }
  let(:item) { make_item(staff) }

  it "stores the claimer email and student ID" do
    claim = Claim.file!(item:, user: student, email: "owner@demo.test", student_id: "1155000099", evidence: "sticker")

    expect(claim.reload.email).to eq("owner@demo.test")
    expect(claim.student_id).to eq("1155000099")
  end

  it "rejects a claim after the window, and a named item can end the window at once" do
    item.update!(claim_window_ends_at: 1.minute.ago)

    expect {
      Claim.file!(item:, user: student, email: "a@b.co", student_id: "1", evidence: "x")
    }.to raise_error(Claim::NotAllowed)

    named = make_item(staff, owner_name: "Chan Tai Man", description: "Keys")
    named.end_claim_window_now!
    expect(named.reload).not_to be_claimable
    expect { item.end_claim_window_now! }.to raise_error(Item::NotAllowed)
  end
end
