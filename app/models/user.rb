class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable
	belongs_to :organizer, class_name: "Game", optional: true
	belongs_to :sponsor, class_name: "Game", optional: true
	belongs_to :predictors, class_name: "Match", optional: true
	has_one :bank_detail, dependent: :destroy
	has_many :predictions, dependent: :destroy

	def organizer_bank_detail(game)
		self.create_bank_detail(name: game['bank_name'], branch: game['bank_branch'], account_no: game['bank_account_number'], references:  game['bank_reference'], others: game['bank_others']	)
	end
end
