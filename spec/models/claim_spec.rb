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
      Claim.file!(item:, user: student, email: "a@b.co", student_id: "1155000001", evidence: "x")
    }.to raise_error(Claim::NotAllowed)

    named = make_item(staff, owner_name: "Chan Tai Man", description: "Keys")
    named.end_claim_window_now!
    expect(named.reload).not_to be_claimable
    expect { item.end_claim_window_now! }.to raise_error(Item::NotAllowed)
  end

  it "requires a 10-digit integer student ID" do
    %w[abc 115500009 11550000999 -115500009 11550000.9 11550000ab].each do |invalid_id|
      expect {
        Claim.file!(item:, user: student, email: "owner@demo.test", student_id: invalid_id, evidence: "sticker")
      }.to raise_error(ActiveRecord::RecordInvalid, /Student ID must be a 10-digit integer/)
    end

    claim = Claim.file!(item:, user: student, email: "owner@demo.test", student_id: " 1155000099 ", evidence: "sticker")
    expect(claim.student_id).to eq("1155000099")
  end

  it "allows only one successful claim and notifies staff of a further claim" do
    other = make_student("other@demo.test")
    first = Claim.file!(item:, user: student, email: "a@b.co", student_id: "1155000011", evidence: "one")
    second = Claim.file!(item:, user: other, email: "b@b.co", student_id: "1155000022", evidence: "two")

    first.approve!(staff)

    expect(first.reload.status).to eq("approved")
    expect(second.reload.status).to eq("unsuccessful")
    expect { second.approve!(staff) }.to raise_error(Claim::NotAllowed)
    expect(item.claims.where(status: "approved").count).to eq(1)
    expect(Notification.where(item: item, user_id: nil).order(:id).pluck(:message)).to eq([
      "Claim on item ##{item.id}",
      "Further claim on item ##{item.id}"
    ])
    expect(student.notifications.pluck(:message)).to eq([ "Your claim was approved. Please collect item ##{item.id}" ])
    expect(other.notifications).to be_empty
  end
end
