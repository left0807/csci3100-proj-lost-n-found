require "rails_helper"

RSpec.describe "Login", type: :request do
  let(:facility) { Facility.create!(name: "University Library") }
  let(:staff) do
    User.create!(email: "library.staff@demo.test", password: "password", role: "staff", facilities: [ facility ], name: "Library Staff")
  end

  it "logs in with the right password and rejects a wrong one" do
    post session_path, params: { email: staff.email, password: "password" }
    expect(response).to redirect_to(root_path)

    post session_path, params: { email: staff.email, password: "wrong-password" }
    expect(response).to have_http_status(422)
  end
end
