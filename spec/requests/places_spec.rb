require "rails_helper"
require Rails.root.join("db/cuhk_places")

RSpec.describe "Found items map", type: :request do
  it "keeps the campus directory in Chinese and English" do
    library = CUHK_PLACES.find { |place| place[:code] == "H3" }
    expect(library[:name_en]).to eq("UNIVERSITY LIBRARY")
    expect(library[:name_zh]).to eq("大學圖書館")
    expect(CUHK_PLACES.size).to eq(182)
  end

  it "loads the map above the found items and omits the area-grouped building directory" do
    get items_path

    expect(response).to have_http_status(:ok)
    expect(response.body).not_to include("CENTRAL CAMPUS")
    expect(response.body).not_to include("中央校園")
    expect(response.body).not_to include("大學圖書館")
    expect(response.body).to include("campus-map")
    expect(response.body).not_to include(">Places<")
    expect(response.body).to include("OpenStreetMap")
    expect(response.body).to include("22.42")
    expect(response.body).to include("114.21")
    expect(stamp_list).to eq([])
  end

  it "shows one stamp at the facility position with the name and the count" do
    library = make_facility("University Library", latitude: 22.419544, longitude: 114.204777)
    staff = make_staff(library)
    make_item(staff)
    make_item(staff, description: "Black wallet")

    get items_path

    stamps = stamp_list
    expect(stamps.size).to eq(1)
    expect(stamps.first).to eq(
      "label" => "University Library",
      "count" => 2,
      "latitude" => "22.419544",
      "longitude" => "114.204777",
      "items_path" => items_path(facility_id: library.id)
    )
  end

  it "shows the building code and Chinese name on a stamp when the facility has them" do
    library = Facility.create!(name: "UNIVERSITY LIBRARY", code: "H3", name_zh: "大學圖書館", area_en: "CENTRAL CAMPUS", area_zh: "中央校園", latitude: 22.419544, longitude: 114.204777)
    staff = make_staff(library)
    make_item(staff)

    get items_path

    stamps = stamp_list
    expect(stamps.size).to eq(1)
    expect(stamps.first).to include(
      "label" => "H3 UNIVERSITY LIBRARY 大學圖書館",
      "code" => "H3",
      "count" => 1,
      "latitude" => "22.419544",
      "longitude" => "114.204777",
      "items_path" => items_path(facility_id: library.id)
    )
    expect(stamp_list.first.values.join(" ")).not_to include("CENTRAL CAMPUS")
    expect(stamp_list.first.values.join(" ")).not_to include("中央校園")
  end

  it "leaves a collected item out of the count" do
    library = make_facility("University Library", latitude: 22.419544, longitude: 114.204777)
    staff = make_staff(library)
    make_item(staff)
    make_item(staff, description: "Black wallet")
    make_item(staff, status: "collected", description: "Red jacket")

    get items_path

    expect(stamp_list).to eq([
      {
        "label" => "University Library",
        "count" => 2,
        "latitude" => "22.419544",
        "longitude" => "114.204777",
        "items_path" => items_path(facility_id: library.id)
      }
    ])
  end

  it "counts an available item and a claim-pending item" do
    library = make_facility("University Library", latitude: 22.419544, longitude: 114.204777)
    staff = make_staff(library)
    make_item(staff, status: "available")
    make_item(staff, description: "Black wallet", status: "claim_pending")

    get items_path

    expect(stamp_list).to eq([
      {
        "label" => "University Library",
        "count" => 2,
        "latitude" => "22.419544",
        "longitude" => "114.204777",
        "items_path" => items_path(facility_id: library.id)
      }
    ])
  end

  it "omits a facility with no outstanding items" do
    library = make_facility("University Library")
    make_facility("Science Centre")
    closed = make_facility("Sports Centre", latitude: 22.1, longitude: 114.1)
    librarian = make_staff(library, "lib@demo.test")
    coach = make_staff(closed, "sports@demo.test")
    make_item(librarian)
    make_item(coach, status: "collected")

    get items_path

    expect(stamp_list.map { |stamp| [ stamp["label"], stamp["count"] ] }).to eq([ [ "University Library", 1 ] ])
    expect(response.body).to include("University Library")
    expect(response.body).to include("Sports Centre")
    expect(stamp_list.map { |stamp| stamp["label"] }).not_to include("Science Centre")
    expect(response.body).not_to include("22.1")
    expect(response.body).not_to include("114.1")
  end

  it "leaves owner name, student ID, staff note, storage place, and claim evidence off the page" do
    library = make_facility("University Library")
    staff = make_staff(library)
    item = make_item(
      staff,
      owner_name: "Chan Tai Man",
      owner_student_id: "1155000099",
      staff_note: "Name card inside",
      storage_place: "Cage A"
    )
    Claim.file!(item:, user: make_student, email: "ada@demo.test", student_id: "1155000001", evidence: "blue sticker on the lid")

    get items_path

    stamp = stamp_list.first
    expect(stamp["label"]).to eq("University Library")
    expect(stamp["count"]).to eq(1)
    expect(stamp["items_path"]).to eq(items_path(facility_id: library.id))
    expect(response.body).not_to include("Chan Tai Man")
    expect(response.body).not_to include("1155000099")
    expect(response.body).not_to include("1155000001")
    expect(response.body).not_to include("Name card inside")
    expect(response.body).not_to include("Cage A")
    expect(response.body).not_to include("blue sticker on the lid")
  end

  it "omits a facility that has items but no position" do
    library = Facility.create!(name: "University Library")
    staff = make_staff(library)
    make_item(staff)

    get items_path

    expect(stamp_list).to eq([])
    expect(response.body).to include("Blue bottle")
    expect(response.body).to include("University Library")
  end

  it "filters the list to the facility chosen on the map" do
    library = make_facility("University Library", latitude: 22.419544, longitude: 114.204777)
    sports = make_facility("Sports Centre", latitude: 22.418594, longitude: 114.211111)
    librarian = make_staff(library, "lib@demo.test")
    coach = make_staff(sports, "sports@demo.test")
    make_item(librarian, description: "Silver laptop")
    make_item(coach, description: "Red backpack")

    get items_path
    library_stamp = stamp_list.find { |stamp| stamp["label"] == "University Library" }

    get library_stamp["items_path"]

    expect(response.body).to include("Silver laptop")
    expect(response.body).not_to include("Red backpack")
    expect(response.body).to match(/value="#{library.id}"[^>]*selected="selected"|selected="selected"[^>]*value="#{library.id}"/)
    expect(response.body).to include("campus-map")
  end

  it "shows items at a second facility as a separate stamp" do
    library = make_facility("University Library", latitude: 22.419544, longitude: 114.204777)
    sports = make_facility("Sports Centre", latitude: 22.418594, longitude: 114.211111)
    librarian = make_staff(library, "lib@demo.test")
    coach = make_staff(sports, "sports@demo.test")
    make_item(librarian)
    make_item(librarian, description: "Black wallet")
    make_item(coach)

    get items_path

    expect(stamp_list).to contain_exactly(
      {
        "label" => "University Library",
        "count" => 2,
        "latitude" => "22.419544",
        "longitude" => "114.204777",
        "items_path" => items_path(facility_id: library.id)
      },
      {
        "label" => "Sports Centre",
        "count" => 1,
        "latitude" => "22.418594",
        "longitude" => "114.211111",
        "items_path" => items_path(facility_id: sports.id)
      }
    )
  end

  def stamp_list
    json = response.body[/<script type="application\/json"[^>]*>(.*?)<\/script>/m, 1]
    JSON.parse(json)
  end
end
