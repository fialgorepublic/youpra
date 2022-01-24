class MatchResultPolicy < ApplicationPolicy
  attr_reader :user, :match_result

  def initialize(user, match_result)
    @user = user
    @match_result = match_result
  end

  def update?
    return true if user&.role_super_admin?
    return false if match_result&.match&.game.blank?

    match_result&.match&.game&.organizer_id == user&.id && match_result&.match&.game&.preload_games != true
  end

  def edit?
    update?
  end

  def destroy?
    update?
  end
end
