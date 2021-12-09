class GamePolicy < ApplicationPolicy
  attr_reader :user, :game

  def initialize(user, game)
    @user = user
    @game = game
  end

  class Scope < Scope
    def resolve
      if user.role_super_admin?
        scope.joins(matches: :predictors)
      else
        scope.joins(matches: :predictors).where(organizer_id: user.id)
      end
    end
  end

  def index?
    user.present?
  end

  def get_matches?
    return true if user&.role_super_admin?
    return false if game&.organizer_id.blank?

    game&.organizer_id == user&.id
  end
end
