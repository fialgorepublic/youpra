class HowToPolicy < ApplicationPolicy
  attr_reader :user, :record

  def initialize(user, record)
    @user = user
    @record = record
  end

  def index?
    return false if @user.blank?

    @user.role_super_admin?
  end

  def show?
    return false if @user.blank?

    @user.role_super_admin?
  end

  def create?
    return false if @user.blank?

    @user.role_super_admin?
  end

  def new?
    create?
  end

  def update?
    return false if @user.blank?

    @user.role_super_admin?
  end

  def edit?
    return false if @user.blank?

    @user.role_super_admin?
  end

  def destroy?
    return false if @user.blank?

    @user.role_super_admin?
  end

end
