class Claim < ApplicationRecord
  belongs_to :item
  belongs_to :user

  enum :status, {
    pending: "pending",
    approved: "approved",
    rejected: "rejected"
  }, default: "pending"

  validates :proof_description, presence: true
  validates :status, presence: true

  validates :user_id, uniqueness: {
    scope: :item_id,
    conditions: -> { where(status: "pending") },
    message: "already has an active pending claim for this item"
  }

  validate :item_must_be_claimable, on: :create

  after_create :move_item_to_claim_pending

  def approve!
    transaction do
      raise ActiveRecord::RecordInvalid, self unless pending?
      raise ActiveRecord::Rollback if item.claims.where(status: "approved").where.not(id: id).exists?

      update!(status: "approved", resolved_at: Time.current)
      item.update!(status: "claim_pending") unless item.collected?
      item.claims.where(status: "pending").where.not(id: id).find_each do |other_claim|
        other_claim.update!(status: "rejected", resolved_at: Time.current)
      end
    end
    approved?
  end

  def reject!
    transaction do
      raise ActiveRecord::RecordInvalid, self unless pending?

      update!(status: "rejected", resolved_at: Time.current)
      if item.claim_pending? && !item.claims.where(status: "approved").exists? && !item.claims.where(status: "pending").exists?
        item.update!(status: "available")
      end
    end
    rejected?
  end

  private

  def item_must_be_claimable
    return if item.blank?

    if item.collected?
      errors.add(:item, "has already been collected and cannot be claimed")
    end
  end

  def move_item_to_claim_pending
    item.update!(status: "claim_pending") if item.available?
  end
end
