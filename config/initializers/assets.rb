# ActiveAdmin 3 registers its entry points here. Propshaft publishes them automatically.
Rails.application.config.assets.precompile ||= []
Rails.application.config.assets.excluded_paths << Rails.root.join('app/assets/stylesheets').to_s

Rails.application.config.dartsass.builds = {
  'application.scss' => 'application.css',
  'active_admin.css.scss' => 'active_admin.css'
}
