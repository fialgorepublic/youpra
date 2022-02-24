class HowToCategory < ApplicationRecord
  mount_uploader :icon, HowToCategoryLogoUploader

  has_many :how_tos, dependent: :destroy

  validates :name, presence: true, uniqueness: { case_sensitive: false }
  # validates :icon, presence: true
end
