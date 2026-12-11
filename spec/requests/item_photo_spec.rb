require "rails_helper"

RSpec.describe "Item photo", type: :request do
  it "serves a picture stored on disk through the app" do
    staff = make_staff(make_facility)
    item = make_item(staff)
    bytes = File.binread(Rails.root.join("db/pixel.png"))

    get item_path(item)
    src = CGI.unescapeHTML(response.body[/src="([^"]+)"/, 1])
    get URI.parse(src).request_uri

    expect(response).to have_http_status(:ok)
    expect(response.body.b).to eq(bytes)
  end

  it "serves the picture when its bytes are in the database" do
    staff = make_staff(make_facility)
    item = make_item(staff)
    bytes = File.binread(Rails.root.join("db/seed_photos/bottle.jpg"))
    blob = ActiveStorage::Blob.create_and_upload!(
      io: StringIO.new(bytes),
      filename: "bottle.jpg",
      content_type: "image/jpeg",
      service_name: "database"
    )
    item.photo.attach(blob)

    get item_path(item)
    src = CGI.unescapeHTML(response.body[/src="([^"]+)"/, 1])
    get URI.parse(src).request_uri

    expect(response).to have_http_status(:ok)
    expect(response.body.b).to eq(bytes)
  end
end
