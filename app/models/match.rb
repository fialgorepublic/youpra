class Match < ApplicationRecord
  belongs_to :home_team, foreign_key: 'home_team_id', class_name: 'Team', dependent: :destroy, optional: true
  belongs_to :away_team, foreign_key: 'away_team_id', class_name: 'Team', dependent: :destroy, optional: true
  after_create :set_match_result
  has_many :predictors, foreign_key: :predictor_id, class_name: 'User'
  has_many :predictions, dependent: :destroy
  has_many :players, dependent: :destroy
  has_one :match_result, dependent: :destroy
  belongs_to :game
  accepts_nested_attributes_for :home_team
  accepts_nested_attributes_for :away_team
  accepts_nested_attributes_for :players
  after_create :generate_link_code

  enum match_status: {
    match_start: '1',
    match_end: '2',
    'Round 1 - Play Complete': '3',
    'Round 2 - In Progress': '4',
    'Final': '5'
  }

  def set_match_result
    self.create_match_result if self.match_result.blank?
  end

  def generate_link_code
    code = rand(100009...999999)
    self.update(link_code: code)
  end

  def total_prize_pool
    amount = game.amount.to_f
    get_amount = ApplicationController.helpers.player_put_in_amount(amount)
    value =  get_amount * amount
    remaining_amount = amount - value
    if game.playing_purpose == 'Sponsor Prize'
      total_value = remaining_amount
    else
    predictions_count = self.predictions.count
    (remaining_amount * predictions_count) if predictions_count.positive? && self.game&.amount.present?
    end
  end

  def started_time_in_min
    return nil if self.start_time.blank?

    ((DateTime.current - self.start_time.to_datetime) * 24 * 60).to_i if DateTime.current > self.start_time
  end
end
