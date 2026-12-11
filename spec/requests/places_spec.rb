require "rails_helper"
require Rails.root.join("db/cuhk_places")

RSpec.describe "CUHK places", type: :request do
  it "keeps the campus directory in Chinese and English" do
    library = CUHK_PLACES.find { |place| place[:code] == "H3" }
    expect(library[:name_en]).to eq("UNIVERSITY LIBRARY")
    expect(library[:name_zh]).to eq("大學圖書館")
    expect(CUHK_PLACES.size).to eq(182)
  end

  it "loads with no session and omits the area-grouped building directory" do
    Place.create!(code: "H3", area_en: "CENTRAL CAMPUS", area_zh: "中央校園", name_en: "UNIVERSITY LIBRARY", name_zh: "大學圖書館")

    get places_path

    expect(response).to have_http_status(:ok)
    expect(response.body).not_to include("CENTRAL CAMPUS")
    expect(response.body).not_to include("中央校園")
    expect(response.body).not_to include("大學圖書館")
    expect(response.body).to include("campus-map")
    expect(response.body).to include("OpenStreetMap")
    expect(response.body).to include("22.42")
    expect(response.body).to include("114.21")
  end

  it "shows one stamp at the facility position with the name and the count" do
    library = make_facility("University Library", latitude: 22.419544, longitude: 114.204777)
    staff = make_staff(library)
    make_item(staff)
    make_item(staff, description: "Black wallet")

    get places_path

    expect(response.body.scan("facility-stamp").size).to eq(1)
    expect(response.body).to include("University Library")
    expect(response.body).to include('data-count="2"')
    expect(response.body).to include('data-latitude="22.419544"')
    expect(response.body).to include('data-longitude="114.204777"')
    expect(response.body).to include(items_path(facility_id: library.id))
  end

  it "shows the building code and Chinese name on a stamp when the facility has them" do
    library = Facility.create!(name: "UNIVERSITY LIBRARY", code: "H3", name_zh: "大學圖書館", area_en: "CENTRAL CAMPUS", area_zh: "中央校園", latitude: 22.419544, longitude: 114.204777)
    staff = make_staff(library)
    make_item(staff)

    get places_path

    expect(response.body).to include('data-code="H3"')
    expect(response.body).to include("大學圖書館")
    expect(response.body).to include(items_path(facility_id: library.id))
  end

  it "leaves a collected item out of the count" do
    library = make_facility("University Library", latitude: 22.419544, longitude: 114.204777)
    staff = make_staff(library)
    make_item(staff)
    make_item(staff, description: "Black wallet")
    make_item(staff, status: "collected", description: "Red jacket")

    get places_path

    expect(response.body).to include('data-count="2"')
    expect(response.body).to include('data-latitude="22.419544"')
    expect(response.body).to include('data-longitude="114.204777"')
  end

  it "counts an available item and a claim-pending item" do
    library = make_facility("University Library", latitude: 22.419544, longitude: 114.204777)
    staff = make_staff(library)
    make_item(staff, status: "available")
    make_item(staff, description: "Black wallet", status: "claim_pending")

    get places_path

    expect(response.body).to include('data-count="2"')
    expect(response.body).to include('data-latitude="22.419544"')
    expect(response.body).to include('data-longitude="114.204777"')
  end

  it "omits a facility with no outstanding items" do
    library = make_facility("University Library")
    make_facility("Science Centre")
    closed = make_facility("Sports Centre", latitude: 22.1, longitude: 114.1)
    librarian = make_staff(library, "lib@demo.test")
    coach = make_staff(closed, "sports@demo.test")
    make_item(librarian)
    make_item(coach, status: "collected")

    get places_path

    expect(response.body).to include("University Library")
    expect(response.body).not_to include("Science Centre")
    expect(response.body).not_to include("Sports Centre")
    expect(response.body).not_to include("22.1")
    expect(response.body).not_to include("114.1")
  end

  it "leaves owner name, student ID, staff note, storage place, and claim evidence off the page" do
    library = make_facility("University Library")
    staff = make_staff(library)
    item = make_item(
      staff,
      owner_name: "Chan Tai Man",
      owner_student_id: "1155236419",
      staff_note: "Name card inside",
      storage_place: "Cage A"
    )
    Claim.file!(item:, user: make_student, email: "ada@demo.test", student_id: "1155000001", evidence: "blue sticker on the lid")

    get places_path

    expect(response.body).to include("University Library")
    expect(response.body).not_to include("Chan Tai Man")
    expect(response.body).not_to include("1155236419")
    expect(response.body).not_to include("1155000001")
    expect(response.body).not_to include("Name card inside")
    expect(response.body).not_to include("Cage A")
    expect(response.body).not_to include("blue sticker on the lid")
  end

  it "omits a facility that has items but no position" do
    library = Facility.create!(name: "University Library")
    staff = make_staff(library)
    make_item(staff)

    get places_path

    expect(response.body).not_to include("facility-stamp")
  end

  it "shows items at a second facility as a separate stamp" do
    library = make_facility("University Library", latitude: 22.419544, longitude: 114.204777)
    sports = make_facility("Sports Centre", latitude: 22.418594, longitude: 114.211111)
    librarian = make_staff(library, "lib@demo.test")
    coach = make_staff(sports, "sports@demo.test")
    make_item(librarian)
    make_item(librarian, description: "Black wallet")
    make_item(coach)

    get places_path

    expect(response.body.scan("facility-stamp").size).to eq(2)
    expect(response.body).to include("University Library")
    expect(response.body).to include('data-count="2"')
    expect(response.body).to include('data-latitude="22.419544"')
    expect(response.body).to include('data-longitude="114.204777"')
    expect(response.body).to include("Sports Centre")
    expect(response.body).to include('data-count="1"')
    expect(response.body).to include('data-latitude="22.418594"')
    expect(response.body).to include('data-longitude="114.211111"')
  end
end
