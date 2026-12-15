source 'https://rubygems.org'

ruby '3.4.13'

# Ruby 3.4 bundled gems required by Rails and Minitest
gem 'mutex_m'
gem 'base64'
gem 'bigdecimal'
gem 'csv'
gem 'drb'
gem 'ostruct', require: false

# Bundle edge Rails instead: gem 'rails', github: 'rails/rails'
gem 'rails', '~> 7.0.10'
gem 'sprockets-rails'
gem 'pg', '~> 1.1'
# Use Puma as the app server
gem 'puma', '~> 8.2'
gem 'bootsnap', '~> 1.4'
# Use Uglifier as compressor for JavaScript assets
gem 'uglifier', '>= 1.3.0'
# Use CoffeeScript for .js.coffee assets and views
gem 'coffee-rails', '~> 5.0'
# See https://github.com/sstephenson/execjs#readme for more supported runtimes
# gem 'therubyracer',  platforms: :ruby

# Use jquery as the JavaScript library
gem 'jquery-rails', '~> 4.3'
# Turbolinks makes following links in your web application faster. Read more: https://github.com/rails/turbolinks
gem 'turbolinks', '~> 5.2'

gem 'net-smtp'

# Build JSON APIs with ease. Read more: https://github.com/rails/jbuilder
gem 'jbuilder', '~> 2.9'
# bundle exec rake doc:rails generates the API under doc/api.
gem 'sdoc', '~> 1.0', group: :doc

group :development do
  # Spring speeds up development by keeping your application running in the background. Read more: https://github.com/rails/spring
  gem 'spring', '~> 4.1'
  gem 'letter_opener', '~> 1.7'
  gem 'nkf', require: false # Provides kconv for Letter Opener on Ruby 3.4
  gem 'better_errors', '~> 2.5'
  gem 'binding_of_caller', '~> 1.0'
  gem 'listen', '~> 3.1'
end

# Use ActiveModel has_secure_password
# gem 'bcrypt-ruby', '~> 3.1.2'

group :development do
  # Use Capistrano for deployment
  gem 'capistrano', '~> 3.11'
  gem 'capistrano-rails', '~> 1.4'
  gem 'capistrano-bundler', '~> 2.2'
end

# Use debugger
# gem 'debugger', group: [:development, :test]

gem 'bootstrap-sass', '~> 3.4'
gem 'bootstrap_form', '~> 2.7'

gem 'bootstrap-datepicker-rails', '~> 1.8'
gem 'font-awesome-rails', '~> 4.7'

# better links in locales yml.
gem 'it'

# cool js selects
gem 'select2-rails', '~> 4.0'

gem 'groupdate', '~> 4.1'
gem 'chartkick', '~> 3.0'

gem 'actionview-encoded_mail_to', '~> 1.0'
gem 'rails_autolink', '~> 1.1'

# admin stuff
gem 'activeadmin', '~> 2.6'
gem 'kaminari-i18n', '~> 0.5'
# Authentication with Devise
gem 'devise', '~> 4.7'

# static pages
gem 'high_voltage', '~> 3.1'

# cron scheduling
gem 'whenever', '~> 0.10', require: false

gem 'dotenv-rails', '~> 2.7'

group :production do
  gem 'dkim', '~> 1.0'
  gem 'exception_notification', '~> 4.4'
end

gem 'rack-attack', '~> 6.7.0'
gem 'redis', '~> 5.0.7'

# TODO: Remove this pin after upgrading to a Rails version that supports Minitest 6.
gem 'minitest', '~> 5.0', require: false, group: :test
gem 'simplecov', '~> 0.16.0', :require => false, :group => :test

gem 'capybara', '~> 3.31'
gem 'selenium-webdriver', '~> 4.0', group: :test
