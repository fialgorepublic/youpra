class Game < ApplicationRecord
  attr_writer :current_step, :bank_name, :bank_branch, :bank_account_number, :bank_reference, :bank_others
  attr_accessor :current_step_no
  belongs_to :sport, optional: true
  belongs_to :league
  belongs_to :preload_game, optional: true
  belongs_to :organizer, class_name: "User", optional: true
  has_one :sponsor, foreign_key: :sponsor_id , class_name: "User"
  has_one :prize, dependent: :destroy
  has_many :matches, dependent: :destroy
  has_one :advertise, dependent: :destroy
  accepts_nested_attributes_for :matches
  accepts_nested_attributes_for :organizer
  accepts_nested_attributes_for :sponsor
  accepts_nested_attributes_for :advertise
  accepts_nested_attributes_for :prize
  accepts_nested_attributes_for :league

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
    'Players must pay into organizers bank account & organizer pays winner': '3',
    'Players must pay online before they make prediction': '4'
  }

  enum sponsor_pay_option: {
    'Sponsor pays online and player withdraws winning from site': '1',
    'Winners to collect from sponsor': '2'
  }

  enum pay_option_type: {
    'Calculate entry fee to include admin fee?': '1',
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
    'Promote sponsor brand also?': '3'
  }

  def current_step
    @current_step || steps.first
  end

   def current_step_no
    @current_step_no || 1
  end

  def steps
    %w[first second third fourth fifth sixth]
  end

  def next_step
    self.current_step = steps[steps.index(current_step)+1]
    self.current_step_no = steps.index(current_step)
  end

  def previous_step
    self.current_step = steps[steps.index(current_step)-1]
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

end
