require "rails_helper"

RSpec.describe User, type: :model do
  let(:library) { Organization.create!(name: "University Library", code: "ULIB") }

  describe "validations and authentication" do
    it "is valid for a student without an organization" do
      user = User.new(
        name: "Alex Chan",
        email: "alex@example.com",
        password: "Password123!",
        role: "student"
      )
      expect(user).to be_valid
      expect(user.authenticate("Password123!")).to eq(user)
    end

    it "is invalid without a name" do
      user = User.new(name: nil, email: "alex@example.com", password: "Password123!", role: "student")
      expect(user).not_to be_valid
    end

    it "is invalid without an email" do
      user = User.new(name: "Alex Chan", email: nil, password: "Password123!", role: "student")
      expect(user).not_to be_valid
    end

    it "is invalid with a duplicate email (case-insensitive)" do
      User.create!(name: "Alex Chan", email: "alex@example.com", password: "Password123!", role: "student")
      duplicate = User.new(name: "Other Alex", email: "ALEX@example.com", password: "Password123!", role: "student")
      expect(duplicate).not_to be_valid
    end

    it "requires an organization when role is staff" do
      staff_without_org = User.new(
        name: "Sam Wong",
        email: "sam@example.com",
        password: "Password123!",
        role: "staff",
        organization: nil
      )
      expect(staff_without_org).not_to be_valid
      expect(staff_without_org.errors[:organization]).to be_present

      staff_with_org = User.new(
        name: "Sam Wong",
        email: "sam@example.com",
        password: "Password123!",
        role: "staff",
        organization: library
      )
      expect(staff_with_org).to be_valid
    end
  end
end
