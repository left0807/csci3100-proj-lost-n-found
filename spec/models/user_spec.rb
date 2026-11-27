require "rails_helper"

RSpec.describe User do
  it "requires a facility for staff" do
    user = User.new(email: "staff@demo.test", password: "password", role: "staff")

    expect(user).not_to be_valid
    expect(user.errors[:facility]).to be_present
  end

  it "accepts a student with no facility" do
    user = User.new(email: "student@demo.test", password: "password", role: "student")

    expect(user).to be_valid
  end
end
