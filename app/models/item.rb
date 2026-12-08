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
end