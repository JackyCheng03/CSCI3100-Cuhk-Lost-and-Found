class Item < ApplicationRecord
  belongs_to :organization
  belongs_to :user, optional: true
  has_many :claims, dependent: :destroy

  enum :status, {
    available: "available",
    claim_pending: "claim_pending",
    collected: "collected"
  }, default: "available"

  validates :title, presence: true
  validates :category, presence: true
  validates :status, presence: true

  def mark_collected!
    transaction do
      return false unless claims.where(status: "approved").exists?

      update!(status: "collected")
      claims.where(status: "pending").find_each do |pending_claim|
        pending_claim.update!(status: "rejected", resolved_at: Time.current)
      end
      true
    end
  end
end
