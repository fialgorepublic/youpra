class AdvertisePolicy < ApplicationPolicy
  attr_reader :user, :advertise

  def initialize(user, advertise)
    @user = user
    @advertise = advertise
  end

  def update?
    return true if user&.role_super_admin? || user&.role_advertiser?
    return false if advertise&.game.blank?

    advertise&.game&.organizer_id == user&.id
  end

  def edit?
    update?
  end

  def destroy?
    update?
  end
end
