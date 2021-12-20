class PredictionPolicy < ApplicationPolicy
  attr_reader :user, :prediction

  def initialize(user, prediction)
    @user = user
    @prediction = prediction
  end

  def update?
    return true if user&.role_super_admin?
    return false if prediction&.match&.game.blank?

    prediction&.match&.game&.organizer_id == user&.id
  end

  def edit?
    update?
  end

  def destroy?
    update?
  end
end
