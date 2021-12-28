# Use this file to easily define all of your cron jobs.
#
# It's helpful, but not entirely necessary to understand cron before proceeding.
# http://en.wikipedia.org/wiki/Cron

# Example:
#
# set :output, "/path/to/my/cron_log.log"
#
# every :day, at: '12:20am' do
#   set :environment, 'production'
#   rake "preloaded_games_v2", :output => { :error => 'log/cron/preload_game_error.log', :standard => 'log/cron/preload_game_access.log' }
# end

# every '*/1 * * * *' do
#   set :environment, 'production'
#   rake "score_update:all", :output => { :error => 'log/cron/preload_game_score_update_error.log', :standard => 'log/cron/preload_game_score_update_access.log' }
# end

every :day, at: "12:00am" do
  set :environment, "production"
  rake "load_preload_games:all", :output => { :error => "log/cron/preload_game_error.log", :standard => "log/cron/preload_game_access.log" }
end

every '*/1 * * * *' do
  set :environment, 'production'
  rake "score_update_v2:all", :output => { :error => 'log/cron/preload_game_score_update_error.log', :standard => 'log/cron/preload_game_score_update_access.log' }
end

#
# every 4.days do
#   runner "AnotherModel.prune_old_records"
# end

# Learn more: http://github.com/javan/whenever
