class AdvertiseBannerPolicy < ApplicationPolicy
  attr_reader :user, :advertise_banner

  def initialize(user, advertise_banner)
    @user = user
    @advertise_banner = advertise_banner
  end

  def index?
    update?
  end

  def new?
    update?
  end

  def create?
    update?
  end

  def update?
    if user&.role_super_admin?
      true
    else
      false
    end
  end

  def show?
    update?
  end

  def edit?
    update?
  end

  def destroy?
    update?
  end
end
