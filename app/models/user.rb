class User < ApplicationRecord
  has_secure_password

  belongs_to :organization, optional: true
  has_many :items, dependent: :nullify
  has_many :claims, dependent: :destroy

  enum :role, { student: "student", staff: "staff" }, default: "student"

  validates :name, presence: true
  validates :email, presence: true, uniqueness: { case_sensitive: false }
  validates :organization, presence: true, if: :staff?
end
