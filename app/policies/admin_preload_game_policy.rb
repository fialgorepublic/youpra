class AdminPreloadGamePolicy < ApplicationPolicy
  attr_reader :user, :record

  def initialize(user, record)
    @user = user
    @record = record
  end

  def index?
    super_admin?(@user) || preload_game_admin?(@user)
  end

  def show?
    super_admin?(@user)
  end

  def create?
    super_admin?(@user)
  end

  def new?
    super_admin?(@user)
  end

  def update?
    super_admin?(@user)
  end

  def edit?
    super_admin?(@user)
  end

  def destroy?
    super_admin?(@user)
  end

  def toggle_status?
    super_admin?(@user)
  end

  def score?
    super_admin?(@user) || preload_game_admin?(@user)
  end

  def save_score?
    super_admin?(@user) || preload_game_admin?(@user)
  end

  def upload_players?
    super_admin?(@user)
  end

  private

  def super_admin?(user)
    return false if user.blank?

    user.role_super_admin?
  end

  def preload_game_admin?(user)
    return false if user.blank?

    user.role_preload_game_admin?
  end

end
