desc "Clear Logs"
namespace :clear_logs do
  task all: :environment do
    Rake::Task['log:clear'].execute
    Dir.foreach(Rails.root.join('log', 'cron').to_s) do |f|
      next if Dir.exists?(f)
      file = File.new("#{Rails.root.join('log', 'cron').to_s}/#{f}", 'w')
      file.rewind
      file.truncate(0)
      file.close
    end
  end
end
