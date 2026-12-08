require "rails_helper"

RSpec.describe Item, type: :model do
  let(:library) { Organization.create!(name: "University Library", code: "ULIB") }

  describe "validations and defaults" do
    it "defaults status to available when valid" do
      item = Item.new(
        organization: library,
        title: "Black Umbrella",
        category: "other",
        location_found: "Main Library G/F"
      )
      expect(item).to be_valid
      expect(item.status).to eq("available")
    end

    it "is invalid without a title" do
      item = Item.new(organization: library, title: nil, category: "other")
      expect(item).not_to be_valid
    end

    it "is invalid without a category" do
      item = Item.new(organization: library, title: "Black Umbrella", category: nil)
      expect(item).not_to be_valid
    end

    it "is invalid without an organization" do
      item = Item.new(organization: nil, title: "Black Umbrella", category: "other")
      expect(item).not_to be_valid
    end
  end
end
