class TypeThreeDetail < ApplicationRecord
  belongs_to :player
  # validates :actual_points_awarded, presences: true

  def self.update_or_create(attributes)
    assign_or_new(attributes).save
  end
  
  def self.assign_or_new(attributes)
    obj = first || new
    obj.assign_attributes(attributes)
    obj
  end
end
