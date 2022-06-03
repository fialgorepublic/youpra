class AddPlayerNotPlayingEmailSentToPredictions < ActiveRecord::Migration[5.2]
  def change
    add_column :predictions, :player_not_playing_email_sent, :boolean
  end
end
