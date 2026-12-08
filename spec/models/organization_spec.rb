require "rails_helper"

RSpec.describe Organization, type: :model do
  describe "validations" do
    it "is valid with a name and unique code" do
      org = Organization.new(name: "University Library", code: "ULIB", location: "Central Campus")
      expect(org).to be_valid
    end

    it "is invalid without a name" do
      org = Organization.new(name: nil, code: "ULIB")
      expect(org).not_to be_valid
      expect(org.errors[:name]).to be_present
    end

    it "is invalid without a code" do
      org = Organization.new(name: "University Library", code: nil)
      expect(org).not_to be_valid
      expect(org.errors[:code]).to be_present
    end

    it "is invalid with a duplicate code (case-insensitive)" do
      Organization.create!(name: "University Library", code: "ULIB")
      duplicate = Organization.new(name: "Another Library", code: "ulib")
      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:code]).to be_present
    end
  end
end
