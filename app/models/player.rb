class Player < ApplicationRecord
  before_save :default_values
  belongs_to :match, optional: true
  belongs_to :preload_game, optional: true
  has_many :on_one_predictions, foreign_key: 'player_one_id'
  has_many :on_two_predictions, foreign_key: 'player_two_id'
  mount_uploader :country_flag, PlayerImgUploaderUploader
  mount_uploader :player_image, PlayerImgUploaderUploader

  private

  def default_values
    self.is_playing = true if self.is_playing.nil?
  end
end
