class TypeThreeDetail < ApplicationRecord
  belongs_to :player
  # validates :actual_points_awarded, presences: true
end
