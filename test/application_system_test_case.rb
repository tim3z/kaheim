require "test_helper"

class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  # Exercise real form tokens, including Turbo and ActiveAdmin's JavaScript submissions.
  setup do
    @previous_forgery_protection = ActionController::Base.allow_forgery_protection
    ActionController::Base.allow_forgery_protection = true
  end

  teardown do
    ActionController::Base.allow_forgery_protection = @previous_forgery_protection
  end

  # Rails 7.1 preloads the driver before Selenium applies the service environment.
  if ENV["SE_GECKODRIVER"].present?
    Selenium::WebDriver::Firefox::Service.driver_path = ENV["SE_GECKODRIVER"]
  end

  driven_by :selenium, using: :firefox, screen_size: [1400, 1400]
end
