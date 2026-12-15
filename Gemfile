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
gem 'rails', '~> 8.1.0'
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

group :development do
  # Spring speeds up development by keeping your application running in the background. Read more: https://github.com/rails/spring
  gem 'spring', '~> 4.1'
  gem 'letter_opener', '~> 1.7'
  gem 'nkf', require: false # Provides kconv for Letter Opener on Ruby 3.4
  gem 'better_errors', '~> 2.5'
  gem 'binding_of_caller', '~> 2.0'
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

gem 'dartsass-sprockets', '~> 3.2'
# Uberspace has glibc 2.17. Sass Embedded 1.100.0 requires glibc 2.18 on x86_64 Linux.
gem 'sass-embedded', '1.99.0'
gem 'bootstrap', '~> 5.3.0'
gem 'bootstrap_form', '~> 5.6'

gem 'font-awesome-rails', '~> 4.7'

# better links in locales yml.
gem 'it'

# cool js selects
gem 'select2-rails', '~> 4.0'

gem 'groupdate', '~> 6.8'
gem 'chartkick', '~> 5.3', '>= 5.3.1'

gem 'actionview-encoded_mail_to', '~> 1.0'
gem 'rails_autolink', '~> 1.1'

# admin stuff
gem 'activeadmin', '~> 3.1'
gem 'kaminari-i18n', '~> 0.5'
# Authentication with Devise
gem 'devise', '~> 5.0', '>= 5.0.4'

# static pages
gem 'high_voltage', '~> 5.0'

# cron scheduling
gem 'whenever', '~> 1.1', '>= 1.1.4', require: false

gem 'dotenv', '~> 3.2'

group :production do
  gem 'dkim', '~> 1.0'
  gem 'exception_notification', '~> 5.0', '>= 5.0.1'
end

gem 'rack-attack', '~> 6.8'
gem 'redis', '~> 6.1', '>= 6.1.1'

gem 'simplecov', '~> 1.3', '>= 1.3.2', require: false, group: :test

gem 'capybara', '~> 3.31'
gem 'selenium-webdriver', '~> 4.0', group: :test
