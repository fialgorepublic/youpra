# Be sure to restart your server when you modify this file.

# Version of your assets, change this if you want to expire all your assets.
Rails.application.config.assets.version = '1.0'

# Add additional assets to the asset load path.
# Rails.application.config.assets.paths << Emoji.images_path
# Add Yarn node_modules folder to the asset load path.
Rails.application.config.assets.paths << Rails.root.join('node_modules')
Rails.application.config.assets.paths << Rails.root.join('vendor')

# Precompile additional assets.
# application.js, application.css, and all non-JS/CSS in the app/assets
# folder are already added.
Rails.application.config.assets.precompile += %w( dashboard.js dashboard.css )
Rails.application.config.assets.precompile += %w( themes/youpra/* )
Rails.application.config.assets.precompile += %w( themes/dashboard/fonts/* )
Rails.application.config.assets.precompile += %w( themes/dashboard/images/* )
Rails.application.config.assets.precompile += %w( themes/dashboard/node_modules/mdi/fonts/* )
Rails.application.config.assets.precompile += %w( themes/dashboard/node_modules/simple-line-icons/fonts/* )
Rails.application.config.assets.precompile += %w( themes/dashboard/node_modules/flag-icon-css/flags/* )
Rails.application.config.assets.precompile += %w( themes/dashboard/node_modules/font-awesome/fonts/* )
