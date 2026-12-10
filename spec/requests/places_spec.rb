require "rails_helper"
require Rails.root.join("db/cuhk_places")

RSpec.describe "CUHK places", type: :request do
  it "keeps the campus directory in Chinese and English" do
    library = CUHK_PLACES.find { |place| place[:code] == "H3" }
    expect(library[:name_en]).to eq("UNIVERSITY LIBRARY")
    expect(library[:name_zh]).to eq("大學圖書館")
    expect(CUHK_PLACES.size).to eq(182)
  end

  it "shows both names" do
    Place.create!(code: "H3", area_en: "CENTRAL CAMPUS", area_zh: "中央校園", name_en: "UNIVERSITY LIBRARY", name_zh: "大學圖書館")

    get places_path

    expect(response.body).to include("UNIVERSITY LIBRARY")
    expect(response.body).to include("大學圖書館")
    expect(response.body).to include("CENTRAL CAMPUS")
    expect(response.body).to include("中央校園")
  end
end
