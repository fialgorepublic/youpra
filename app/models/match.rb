class Match < ApplicationRecord
  attr_accessor :local_time_zone_dmc # local time zone during match create.
  belongs_to :home_team, foreign_key: 'home_team_id', class_name: 'Team', dependent: :destroy, optional: true
  belongs_to :away_team, foreign_key: 'away_team_id', class_name: 'Team', dependent: :destroy, optional: true
  after_create :set_match_result
  after_save :set_match_title
  has_many :predictors, foreign_key: :predictor_id, class_name: 'User'
  has_many :predictions, dependent: :destroy
  has_many :players, dependent: :destroy
  has_many :payment_requests, dependent: :restrict_with_error, as: :pay_req_able
  has_one :match_result, dependent: :destroy
  belongs_to :game
  accepts_nested_attributes_for :home_team
  accepts_nested_attributes_for :away_team
  accepts_nested_attributes_for :players
  after_create :generate_link_code
  before_save :update_start_time

  enum match_status: {
    match_start: '1',
    match_end: '2'
  }

  def set_match_result
    self.create_match_result if self.match_result.blank?
  end

  def set_match_title
    title = nil
    if (1..2).include?(self.game&.sport&.sport_type)
      title = "#{self.home_team&.title} VS #{self.away_team&.title}"
    elsif self.game&.sport&.sport_type == 3
      title = self.game&.preload_game&.title&.present? ? self.game&.preload_game&.title : self.game&.league&.name
    end
    update_column(:title, title) if title.present?
  end

  def generate_link_code
    code = rand(100009...999999)
    self.update(link_code: code)
  end

  def total_prize_pool
    amount = game.amount.to_f
    get_amount = ApplicationController.helpers.player_put_in_amount(amount)
    value =  get_amount * amount
    if game.pay_option_before_type_cast == '1' || game.pay_option_before_type_cast == '2' || game.pay_option_before_type_cast == '3'
      remaining_amount = amount
    else
      remaining_amount = amount - value
    end
    if game.playing_purpose == 'Sponsor Prize'
      # total_value = remaining_amount
      remaining_amount = amount
    else
    predictions_count = self.predictions.count
    (remaining_amount * predictions_count) if predictions_count.positive? && self.game&.amount.present?
    end
  end

  def started_time_in_min
    return nil if self.start_time.blank?

    ((DateTime.current - self.start_time.to_datetime) * 24 * 60).to_i if DateTime.current > self.start_time
  end

  def update_start_time
    begin
      if self.game&.preload_games == false && local_time_zone_dmc.present? && start_time.present? && start_date_before_type_cast.present? && start_time_before_type_cast.present?
        self.start_time = ActiveSupport::TimeZone[local_time_zone_dmc].parse("#{start_date_before_type_cast} #{start_time_before_type_cast}").utc
      end
    rescue => e
      puts "info error: update_start_time #{e}"
    end
  end

  def payment_required_for_prediction?
    !(self.game.playing_purpose == "Fun (No physical prize)" || self.game.playing_purpose == "Sponsor Prize" || self.game.pay_option == "We're watching together and will settle in person" || self.game.pay_option_before_type_cast == "3" || self.game.pay_option == "Winner will be responsible to collect from players" || self.game.player_contribution == "other")
  end

  def payment_currency_is_zar?
    self.game&.currency&.name == "ZAR"
  end

  def payment_currency
    self.game&.currency&.name
  end

  def show_prediction_form?
    self.game&.preload_games ? DateTime.current < self.start_time : (self.match_status.nil? ? DateTime.current < self.start_time : false)
  end
end
