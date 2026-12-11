require "rails_helper"

RSpec.describe "Sign up", type: :request do
  let!(:library) { Facility.create!(name: "University Library") }

  it "verifies a CUHK email with the prompted code and blocks other addresses" do
    post registration_path, params: { user: { email: "ada@gmail.com", password: "password", role: "student" } }
    expect(response).to have_http_status(422)

    post registration_path, params: { user: { email: "ada@link.cuhk.edu.hk", password: "password", role: "student" } }
    user = User.find_by!(email: "ada@link.cuhk.edu.hk")
    expect(user).not_to be_verified
    expect(response).to redirect_to(verify_registration_path)

    follow_redirect!
    expect(response.body).to include("Your verification code is #{user.verification_code}")

    post session_path, params: { email: user.email, password: "password" }
    expect(response).to have_http_status(422)

    post confirm_registration_path, params: { code: "000000" }
    expect(user.reload).not_to be_verified

    post confirm_registration_path, params: { code: user.verification_code }
    expect(user.reload).to be_verified
    expect(response).to redirect_to(root_path)

    delete session_path
    post session_path, params: { email: user.email, password: "password" }
    expect(response).to redirect_to(root_path)
  end

  it "requires a facility when the new account is staff" do
    post registration_path, params: { user: { email: "lib@cuhk.edu.hk", password: "password", role: "staff" } }
    expect(response).to have_http_status(422)

    post registration_path, params: {
      user: { email: "lib@cuhk.edu.hk", password: "password", role: "staff", facility_ids: [ library.id ] }
    }
    expect(User.find_by!(email: "lib@cuhk.edu.hk").facilities).to eq([ library ])
  end

  it "groups campus places and stores every facility a staff member selects" do
    central = Facility.create!(name: "UNIVERSITY LIBRARY", area_en: "CENTRAL CAMPUS", area_zh: "中央校園", code: "H3", name_zh: "大學圖書館")
    eastern = Facility.create!(name: "WATER SPORTS CENTRE", area_en: "EASTERN CAMPUS", area_zh: "校園東區", code: "E4")

    get new_registration_path
    expect(response.body).to include("CENTRAL CAMPUS 中央校園")
    expect(response.body).to include("EASTERN CAMPUS 校園東區")
    expect(response.body).to include("H3 UNIVERSITY LIBRARY 大學圖書館")
    expect(response.body).to include("multiple")

    post registration_path, params: {
      user: { email: "lib@cuhk.edu.hk", password: "password", role: "staff", facility_ids: [ central.id, eastern.id ] }
    }
    expect(User.find_by!(email: "lib@cuhk.edu.hk").facilities).to contain_exactly(central, eastern)
  end
end
