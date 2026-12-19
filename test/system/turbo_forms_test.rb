require "application_system_test_case"

class TurboFormsTest < ApplicationSystemTestCase
  test "a request can be corrected and submitted without reloading the document" do
    visit new_request_path
    page.execute_script("window.formMarker = true")
    fill_in "request_title", with: "Room wanted"
    fill_in "request_description", with: "Incomplete"
    fill_in "request_owner_name", with: "Alex"
    fill_in "request_email", with: "alex@example.org"
    check "request_no_spam"
    find("#new_request [type=submit]").click

    assert_selector "#request_description.is-invalid"
    assert_field "request_title", with: "Room wanted"
    assert page.evaluate_script("window.formMarker === true")

    dismiss_confirm { find("a.navbar-brand").click }
    assert_field "request_title", with: "Room wanted"

    fill_in "request_description", with: "Looking for a room"
    assert_difference "Request.count", 1 do
      find("#new_request [type=submit]").click
      assert_current_path created_requests_path
      assert_selector ".alert-success", text: Request.model_name.human
      assert page.evaluate_script("window.formMarker === true")
      refresh
      assert_selector ".alert-success", text: Request.model_name.human
    end
  end
end
