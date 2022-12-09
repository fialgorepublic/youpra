desc "Load all games"
namespace :load_preload_games do
  task all: :environment do
    Rake::Task['gs_cricket:all'].execute
    Rake::Task['gs_mix:all'].execute
    Rake::Task['gs_soccer:all'].execute
    Rake::Task['gs_football:all'].execute
    Rake::Task['gs_formula_one:all'].execute
    Rake::Task['gs_motor_sports:all'].execute
    Rake::Task['gs_golf:all'].execute
    PreloadGame.where(is_admin_game: false).where('match_time <= ?', DateTime.current - 1.day).destroy_all
  end
end
