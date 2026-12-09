require "rails_helper"

RSpec.describe "Items", type: :request do
  let(:library) { Organization.create!(name: "University Library", code: "LIB", location: "Main Campus") }
  let(:science_center) { Organization.create!(name: "Science Centre", code: "SC", location: "Central Campus") }

  let!(:airpods) do
    Item.create!(
      title: "AirPods Pro",
      description: "White charging case with sticker",
      category: "electronics",
      location_found: "University Library 2/F",
      status: "available",
      found_on: Date.current,
      organization: library
    )
  end

  let!(:student_card) do
    Item.create!(
      title: "CUHK Student ID Card",
      description: "Lanyard attached",
      category: "other",
      location_found: "Science Centre LT1",
      status: "claim_pending",
      found_on: Date.yesterday,
      organization: science_center
    )
  end

  describe "GET /items" do
    it "filters items by keyword across title, description, and location_found" do
      get items_path, params: { query: "library" }

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("AirPods Pro")
      expect(response.body).not_to include("CUHK Student ID Card")
    end

    it "filters items by organization, category, and status together" do
      get items_path, params: {
        organization_id: science_center.id,
        category: "other",
        status: "claim_pending"
      }

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("CUHK Student ID Card")
      expect(response.body).not_to include("AirPods Pro")
    end

    it "handles non-matching queries gracefully" do
      get items_path, params: { query: "nonexistent-item-xyz" }

      expect(response).to have_http_status(:ok)
      expect(response.body).not_to include("AirPods Pro")
      expect(response.body).not_to include("CUHK Student ID Card")
    end
  end
end
