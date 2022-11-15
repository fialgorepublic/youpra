class Game < ApplicationRecord
  include GenerateCSV
  attr_writer :current_step
  attr_accessor :bank_name, :bank_branch, :bank_account_number, :bank_reference, :bank_others, :bank_account_name
  belongs_to :sport, optional: true
  belongs_to :league, optional: true
  belongs_to :preload_game, optional: true
  belongs_to :organizer, class_name: "User", optional: true
  belongs_to :currency, optional: true
  belongs_to :admin_preload_game_parent, optional: true, class_name: 'Game', foreign_key: :admin_preload_game_id
  has_one :sponsor, foreign_key: :sponsor_id, class_name: "User"
  has_one :prize, dependent: :destroy
  has_many :matches, dependent: :destroy
  has_many :payment_requests, dependent: :restrict_with_error, as: :pay_req_able
  has_many :admin_preload_games, class_name: 'Game', foreign_key: :admin_preload_game_id
  has_one :advertise, dependent: :destroy
  accepts_nested_attributes_for :matches
  accepts_nested_attributes_for :organizer
  accepts_nested_attributes_for :sponsor
  accepts_nested_attributes_for :advertise
  accepts_nested_attributes_for :prize
  accepts_nested_attributes_for :league

  scope :all_games, -> {includes(:organizer, :currency, :prize, :sport, matches: [:home_team, :away_team]).references(:matches)}
  scope :game_without_advertise, -> { all_games.left_outer_joins(:advertise).where("advertises.game_id IS NULL AND matches.start_time BETWEEN ? AND ?", Time.now, (24.hours.from_now))  }
  scope :organizer_advertises, ->(user) { all_games.joins(:advertise).where("advertises.advertiser_id = ?", user) }

  enum playing_purpose: {
    'Fun (No physical prize)': 'fun',
    'Each Player Put in': 'each_player_contribute',
    'Sponsor Prize': 'sponsor_prize'
  }

  enum player_contribution: {
    cash: '1',
    other: '2'
  }

  enum pay_option: {
    "We're watching together and will settle in person": '1',
    'Winner will be responsible to collect from players': '2',
    'Players pay into organiser’s bank account and organiser pays the winner(s)': '3',
    'Players must pay online before they make prediction': '4'
  }

  enum sponsor_pay_option: {
    'Sponsor pays online and site pays prize money to winner': '1',
    'Winners to collect from sponsor': '2'
  }

  enum pay_option_type: {
    'Calculate entry fee to include Transaction Fee?': '1',
    'Deduct from prize pool': '2',
  }

  enum game_type: {
    type_1: 'rugby/soccer',
    type_2: 'cricker',
    type_3: 'two players'
  }

  enum sponsor_detail_option: {
    'Same as Organizer': '1',
    'Not Same as Organizer': '2',
    # 'Promote sponsor brand also?': '3'
  }

  def current_step
    @current_step || steps.first
  end

  def steps
    %w[first second third fourth fourth_sponsor_pay fifth sixth]
  end

  def next_step
    self.current_step = steps[steps.index(current_step) + 1]
  end

  def previous_step
    self.current_step = steps[steps.index(current_step) - 1]
  end

  def first_step?
    current_step == steps.first
  end

  def last_step?
    current_step == steps.last
  end

  def all_valid?
    steps.all? do |step|
      self.current_step = step
      valid?
    end
  end

  def self.game_reset_able?(step = nil)
    return nil if step.blank? || !step.is_a?(String)

    %w[first second third fourth].include?(step)
  end

  def advertise_payment_source(before_type_cast: false)
    begin
      if before_type_cast.present?
        self.advertise.payment.payment_request.request_source_before_type_cast
      else
        self.advertise.payment.payment_request.request_source
      end
    rescue
      nil
    end
  end

  def sponsor_need_to_pay?
    self.sponsored_game? && self.sponsor_pay_option_before_type_cast == '1'
  end

  def sponsor_payment_status_paid?
    self.sponsor&.payment&.payment_status_paid?
  end

  def sponsor_payment_status_unpaid?
    status = self.sponsor&.payment&.payment_status_unpaid?
    status == nil ? true : status
  end

  def first_match_start_time_passed?
    DateTime.current > self.matches&.first&.start_time if self.matches&.first&.start_time&.present?
  end
end
