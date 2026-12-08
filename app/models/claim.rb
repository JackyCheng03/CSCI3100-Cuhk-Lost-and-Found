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

  # only one active pending claim per item
  validates :user_id, uniqueness: {
    scope: :item_id,
    conditions: -> { where(status: "pending") },
    message: "already has an active pending claim for this item"
  }
end