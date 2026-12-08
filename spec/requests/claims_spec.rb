require 'rails_helper'

RSpec.describe "Claims", type: :request do
  let!(:library) { Organization.create!(name: "University Library", code: "ULIB", location: "Central Campus") }
  let!(:sports)  { Organization.create!(name: "Sports Centre", code: "SC", location: "East Campus") }

  let!(:student) do
    User.create!(
      name: "Austin Student",
      email: "austin@link.cuhk.edu.hk",
      password: "Password123!",
      role: "student"
    )
  end

  let!(:lib_staff) do
    User.create!(
      name: "Library Staff",
      email: "lib_staff@link.cuhk.edu.hk",
      password: "SPassword123!",
      role: "staff",
      organization: library
    )
  end

  let!(:sports_staff) do
    User.create!(
      name: "Sports Staff",
      email: "sports_staff@link.cuhk.edu.hk",
      password: "SPassword123!",
      role: "staff",
      organization: sports
    )
  end

  let!(:item) do
    Item.create!(
      title: "Silver MacBook Air",
      description: "Left in 2/F quiet study area",
      category: "electronics",
      location_found: "2/F Library",
      found_on: Date.today,
      status: "available",
      organization: library
    )
  end

  # Helper method to log in via session
  def login_as(user, password = "Password123!")
    post login_path, params: { email: user.email, password: password }
  end

  describe "POST /items/:item_id/claims" do
    context "when logged in as a student" do
      before { login_as(student, "Password123!") }

      it "successfully creates a claim and redirects to My Claims" do
        expect {
          post item_claims_path(item), params: {
            proof_description: "Has a blue dragon sticker on the cover",
            contact_details: "98765432"
          }
        }.to change(Claim, :count).by(1)

        expect(response).to redirect_to(my_claims_path)
        follow_redirect!
        expect(response.body).to include("Your claim has been submitted")

        claim = Claim.last
        expect(claim.status).to eq("pending")
        expect(claim.user).to eq(student)
        expect(item.reload.status).to eq("claim_pending")
      end

      it "rejects submission when missing proof description" do
        post item_claims_path(item), params: {
          proof_description: "",
          contact_details: "98765432"
        }

        expect(response).to redirect_to(item_path(item))
        follow_redirect!
        expect(CGI.unescapeHTML(response.body)).to include("Proof description can't be blank")
      end
    end

    context "when not logged in" do
      it "redirects to the login page" do
        post item_claims_path(item), params: {
          proof_description: "My laptop",
          contact_details: "98765432"
        }

        expect(response).to redirect_to(login_path)
      end
    end
  end

  describe "PATCH /claims/:id/approve and /claims/:id/reject" do
    let!(:claim) do
      Claim.create!(
        item: item,
        user: student,
        proof_description: "Has an engraving on the bottom",
        contact_details: "91234567",
        status: "pending"
      )
    end

    context "when logged in as the facility's staff" do
      before { login_as(lib_staff, "SPassword123!") }

      it "approves the claim" do
        patch approve_claim_path(claim)

        expect(response).to redirect_to(item_path(item))
        expect(claim.reload.status).to eq("approved")
      end

      it "rejects the claim and reverts item to available if no other pending claims" do
        patch reject_claim_path(claim)

        expect(response).to redirect_to(item_path(item))
        expect(claim.reload.status).to eq("rejected")
        expect(item.reload.status).to eq("available")
      end
    end

    context "when logged in as staff from a DIFFERENT organization" do
      before { login_as(sports_staff, "SPassword123!") }

      it "blocks approval and sets an alert" do
        patch approve_claim_path(claim)

        expect(response).to redirect_to(item_path(item))
        follow_redirect!
        expect(response.body).to include("You are not authorized to manage items for University Library")
        expect(claim.reload.status).to eq("pending")
      end
    end

    context "when logged in as a student" do
      before { login_as(student, "Password123!") }

      it "denies access and redirects away" do
        patch approve_claim_path(claim)
        expect(response).to redirect_to(root_path)
        expect(claim.reload.status).to eq("pending")
      end
    end
  end

  describe "PATCH /items/:id/mark_collected" do
    let!(:claim) do
      Claim.create!(
        item: item,
        user: student,
        proof_description: "Engraved initials",
        contact_details: "91234567",
        status: "approved"
      )
    end

    before do
      item.update!(status: "claim_pending")
      login_as(lib_staff, "SPassword123!")
    end

    it "marks the item as collected" do
      patch mark_collected_item_path(item)

      expect(response).to redirect_to(item_path(item))
      expect(item.reload.status).to eq("collected")
      expect(item.collected?).to be true
    end
  end
end
