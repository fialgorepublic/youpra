class Game < ApplicationRecord
  attr_writer :current_step, :bank_name, :bank_branch, :bank_account_number, :bank_reference, :bank_others, :preload_games, :preload_game_id
  has_one :organizer, foreign_key: :organizer_id , class_name: "User"
  has_one :sponsor, foreign_key: :sponsor_id , class_name: "User"
  has_many :prizes, dependent: :destroy
  has_many :matches, dependent: :destroy
  has_one :advertise, dependent: :destroy
  accepts_nested_attributes_for :matches
  accepts_nested_attributes_for :organizer
  accepts_nested_attributes_for :sponsor
  # accepts_nested_attributes_for :predictors
  accepts_nested_attributes_for :advertise
  accepts_nested_attributes_for :prizes

  enum playing_purpose: {
    fun: 'Fun (No physical prize)',
    each_player_contribute: 'Each Player Put in',
    sponsor: 'Sponsor Prize'
  }

  enum player_contribution: {
    cash: 'Cash',
    other: 'Other'
  }

  enum game_type: {
    type_1: 'rugby/soccer',
    type_2: 'cricker',
    type_3: 'two players'
  }

  # def to_param
  #  "#{id}-#{title.parameterize}"
  # end

  def current_step
    @current_step || steps.first
  end

  def steps
    %w[first second third fourth fifth sixth]
  end

  def next_step
    self.current_step = steps[steps.index(current_step)+1]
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
