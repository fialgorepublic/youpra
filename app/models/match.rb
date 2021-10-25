class Match < ApplicationRecord
  after_create :set_match_result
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

  def set_match_result
    self.create_match_result if self.match_result.blank?
  end
end
