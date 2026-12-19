require 'application_system_test_case'

class AdminAssetsTest < ApplicationSystemTestCase
  include Devise::Test::IntegrationHelpers

  test 'the admin dashboard loads its stylesheet and JavaScript dependencies' do
    sign_in users(:admin)
    visit admin_root_path

    assert_selector 'body.active_admin'
    assert page.evaluate_script(<<~JS)
      Array.from(document.styleSheets).some(sheet => sheet.href?.includes('active_admin-')) &&
        !!window.ActiveAdmin?.ModalDialog && !!window.jQuery?.rails &&
        ['datepicker', 'dialog', 'sortable', 'tabs'].every(name => typeof jQuery.fn[name] === 'function')
    JS
  end
end
