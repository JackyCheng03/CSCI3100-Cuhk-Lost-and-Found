class Organization < ApplicationRecord
  has_many :items, dependent: :destroy

  validates :name, presence: true
  validates :code, presence: true, uniqueness: { case_sensitive: false }
end
