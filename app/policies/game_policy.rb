class GamePolicy < ApplicationPolicy
  attr_reader :user, :game

  def initialize(user, game)
    @user = user
    @game = game
  end

  class Scope < Scope
    def resolve
      if user.role_super_admin?
        scope.joins(:matches).order(created_at: :desc)
      elsif user.role_advertiser?
        scope.left_outer_joins(:advertise).where("advertises.game_id IS NULL")
      else
        scope.joins(:matches).where(organizer_id: user.id).order(created_at: :desc)
      end
    end
  end

  def index?
    user&.role_super_admin? || user&.role_organizer?
  end

  def show?
    user&.role_super_admin? ? true : false
  end

  def get_matches?
    return true if user&.role_super_admin? || user&.role_advertiser?
    return false if game&.organizer_id.blank?

    game&.organizer_id == user&.id
  end

  def check_advertise?
    user&.role_super_admin? ? true : false
  end
end
