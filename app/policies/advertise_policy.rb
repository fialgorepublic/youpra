class AdvertisePolicy < ApplicationPolicy
  attr_reader :user, :advertise

  def initialize(user, advertise)
    @user = user
    @advertise = advertise
  end

  def new?
    true
  end

  def update?
    if user&.role_super_admin? || user&.role_advertiser?
      true
    else
      false
    end
  end

  def edit?
    update?
  end

  def destroy?
    update?
  end

  def change_payment_status?
    update?
  end

  def change_approve_status?
    update?
  end

end
