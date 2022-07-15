class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable
  devise :validatable, password_length: 6..128
  before_save :default_values
  has_many :organizer_games, class_name: "Game", foreign_key: :organizer_id
  belongs_to :sponsor, class_name: "Game", optional: true
  belongs_to :predictors, class_name: "Match", optional: true, foreign_key: :predictor_id
  has_one :bank_detail, dependent: :destroy
  has_one :payment, as: :paymentable, dependent: :restrict_with_error
  # has_many :games, dependent: :destroy
  has_many :predictions, dependent: :destroy
  has_many :advertises, class_name: 'Advertise', foreign_key: :advertiser_id
  has_many :payment_requests, dependent: :restrict_with_error, as: :pay_req_able
  mount_uploader :profile_pic, LogoUploader
  # do not rename any key...
  enum role: {
    unknown: 0,
    super_admin: 1,
    advertiser: 2,
    organizer: 3
  }, _prefix: true

  def organizer_bank_detail(game)
    self.create_bank_detail(name: game['bank_name'], branch: game['bank_branch'], account_no: game['bank_account_number'], references:  game['bank_reference'], others: game['bank_others'] )
  end

  def self.search_organizer(email, organizer)
    get_email = where(email: email).first
    orer_id = "#{organizer}_id"
    if get_email.present?
      if  get_email.send("#{orer_id}")
        true
      else
        false
      end
    end
  end

  def default_values
    self.is_registered = false if self.is_registered.blank?
  end
end
