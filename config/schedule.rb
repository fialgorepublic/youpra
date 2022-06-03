every :day, at: "12:00am" do
  set :environment, "production"
  rake "load_preload_games:all", :output => { :error => "log/cron/preload_game_error.log", :standard => "log/cron/preload_game_access.log" }
end

every :hour do
  set :environment, "production"
  rake "player_not_playing_reminder:all", :output => { :error => "log/cron/preload_game_error.log", :standard => "log/cron/preload_game_access.log" }
end

every '*/1 * * * *' do
  set :environment, 'production'
  rake "score_update_v2:all", :output => { :error => 'log/cron/preload_game_score_update_error.log', :standard => 'log/cron/preload_game_score_update_access.log' }
end

every 7.days do
  set :environment, 'production'
  rake "clear_logs:all", :output => { :error => 'log/cron/preload_game_score_update_error.log', :standard => 'log/cron/preload_game_score_update_access.log' }
end