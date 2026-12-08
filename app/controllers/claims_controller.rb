class ClaimsController < ApplicationController
  before_action :require_login
  before_action :require_student, only: [:create, :my_claims]
  before_action :require_staff, only: [:approve, :reject]

  def my_claims
    @claims = current_user.claims.includes(item: :organization).order(created_at: :desc)
  end
  
  def create
    @item = Item.find(params[:item_id])

    if @item.collected?
      redirect_to item_path(@item), alert: "This item has already been collected."
      return
    end

    @claim = @item.claims.build(claim_params)
    @claim.user = current_user
    @claim.status = "pending"

    if @claim.save
      redirect_to item_path(@item), notice: "Your claim has been submitted for facility staff review."
    else
      redirect_to item_path(@item), alert: @claim.errors.full_messages.join(", ")
    end
  end

  def approve
    claim = Claim.find(params[:id])
    item = claim.item

    authorize_facility_staff!(item)

    if claim.approve!
      redirect_to item_path(item), notice: "Claim by #{claim.user.name} approved."
    else
      redirect_to item_path(item), alert: "Unable to approve this claim."
    end
  end

  def reject
    claim = Claim.find(params[:id])
    item = claim.item

    authorize_facility_staff!(item)

    if claim.reject!
      redirect_to item_path(item), notice: "Claim by #{claim.user.name} was rejected."
    else
      redirect_to item_path(item), alert: "Unable to reject this claim."
    end
  end

  private

  def claim_params
    params.permit(:proof_description, :contact_details)
  end

  def require_student
    unless student?
      redirect_to root_path, alert: "Only students can submit claims."
    end
  end

  def authorize_facility_staff!(item)
    # Ensure staff belongs to the organization responsible for this item
    if current_user.organization_id.present? && current_user.organization_id != item.organization_id
      redirect_to item_path(item), alert: "You are not authorized to manage items for #{item.organization.name}."
    end
  end
end