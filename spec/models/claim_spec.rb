require "rails_helper"

RSpec.describe Claim, type: :model do
  let(:library) { Organization.create!(name: "University Library", code: "ULIB") }

  let(:student) do
    User.create!(
      name: "Austin Wong",
      email: "austin@example.com",
      password: "Password123!",
      role: "student"
    )
  end

  let(:item) do
    Item.create!(
      organization: library,
      title: "Blue Water Bottle",
      category: "other",
      location_found: "2/F Study Area"
    )
  end

  describe "validations and basic rules" do
    it "is valid with proof_description and defaults status to pending" do
      claim = Claim.new(
        item: item,
        user: student,
        proof_description: "Dent near the bottom and a sticker on the lid"
      )
      expect(claim).to be_valid
      expect(claim.status).to eq("pending")
    end

    it "is invalid without proof_description" do
      claim = Claim.new(item: item, user: student, proof_description: "")
      expect(claim).not_to be_valid
    end

    it "prevents the same user from having two pending claims on the same item" do
      Claim.create!(
        item: item,
        user: student,
        proof_description: "First claim details"
      )
      second_claim = Claim.new(
        item: item,
        user: student,
        proof_description: "Second claim details"
      )
      expect(second_claim).not_to be_valid
      expect(second_claim.errors[:user_id]).to be_present
    end
  end

  describe "lifecycle transitions and collection rules" do
    let(:second_student) do
      User.create!(
        name: "Alex Leung",
        email: "alex@example.com",
        password: "Password123!",
        role: "student"
      )
    end

    it "moves an available item to claim_pending when a claim is created" do
      Claim.create!(item: item, user: student, proof_description: "Sticker on base")
      expect(item.reload.status).to eq("claim_pending")
    end

    it "blocks new claims once an item is marked collected" do
      claim = Claim.create!(item: item, user: student, proof_description: "Sticker on base")
      claim.approve!
      item.mark_collected!

      blocked_claim = Claim.new(
        item: item,
        user: second_student,
        proof_description: "Trying to claim a collected item"
      )
      expect(blocked_claim).not_to be_valid
      expect(blocked_claim.errors[:item]).to be_present
    end

    it "rejects other pending claims when an approved claim item is marked collected" do
      first_claim = Claim.create!(item: item, user: student, proof_description: "First claim")
      competing_claim = Claim.create!(item: item, user: second_student, proof_description: "Second claim")

      first_claim.approve!
      expect(item.reload.status).to eq("claim_pending")

      expect(item.mark_collected!).to be(true)
      expect(item.reload.status).to eq("collected")
      expect(competing_claim.reload.status).to eq("rejected")
    end

    it "returns an item to available if its only pending claim is rejected" do
      claim = Claim.create!(item: item, user: student, proof_description: "First claim")
      expect(item.reload.status).to eq("claim_pending")

      claim.reject!
      expect(claim.reload.status).to eq("rejected")
      expect(item.reload.status).to eq("available")
    end
  end
end
