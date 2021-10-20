class Match < ApplicationRecord
  belongs_to :home_team, foreign_key: 'home_team_id', class_name: 'Team', dependent: :destroy
  belongs_to :away_team, foreign_key: 'away_team_id', class_name: 'Team', dependent: :destroy
  has_many :predictors, foreign_key: :predictor_id , class_name: "User"
  has_many :predictions, dependent: :destroy
  has_many :players, dependent: :destroy
  has_one :match_result, dependent: :destroy
  belongs_to :game
  accepts_nested_attributes_for :home_team
  accepts_nested_attributes_for :away_team
  accepts_nested_attributes_for :players

  after_create :set_game_type

  def set_game_type
    if %w(rugby soccer).include?(category)
      update(game_type: 1)
    elsif category == 'cricket'
        update(game_type: 2)
      else
        update(game_type: 3)
    end
  end
end
