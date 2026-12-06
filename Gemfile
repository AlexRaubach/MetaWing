source 'https://rubygems.org'
ruby '4.0.10'

# core

gem 'pg'
gem 'puma'
gem 'rails', '~> 8.1'

# views

gem 'bootstrap'
gem 'coffee-rails'
gem 'font-awesome-rails'
gem 'haml'
gem 'sassc-rails'
gem 'terser'

# core libs

gem 'devise'
gem 'exception_notification'
gem 'jbuilder'
gem 'jquery-rails'
# No longer loaded implicitly as of Ruby 3.4; used by the show controllers
gem 'ostruct'
# gem 'webpacker'

# additional libs

gem 'chartkick'
gem 'chunky_png', require: false
gem 'execjs'
gem 'git'
gem 'groupdate', require: 'groupdate'
gem 'httparty'
gem 'nokogiri'
gem 'oily_png'
gem 'redcarpet'

gem 'turbolinks'

# Reports Ruby GC, heap and Puma metrics to Heroku's dashboard
# (needs the ruby-language-metrics and runtime-heroku-metrics labs features)
gem 'barnes'

# use scout for monitoring
# gem 'scout_apm'

group :development, :test do
  gem 'pry', require: false
  gem 'rspec-rails'
  gem 'seed_dump'
end

group :development do
  gem 'listen'
  gem 'web-console'
end
