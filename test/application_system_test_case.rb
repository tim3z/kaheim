require "test_helper"

class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  # Rails 7.1 preloads the driver before Selenium applies the service environment.
  if ENV["SE_GECKODRIVER"].present?
    Selenium::WebDriver::Firefox::Service.driver_path = ENV["SE_GECKODRIVER"]
  end

  driven_by :selenium, using: :firefox, screen_size: [1400, 1400]
end
