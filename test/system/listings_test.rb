require "application_system_test_case"

class ListingsTest < ApplicationSystemTestCase
  test "sorting by rent keeps details attached to the right offer" do
    offers(:roommate_wanted, :nice_appartment).each do |offer|
      offer.update_columns(email_confirmed_at: Time.current)
    end
    visit offers_path
    find("#sort-button button").click
    find('[data-sort-attr="data-rent"]').click

    rents = all(".sort-item", minimum: 3).map { |item| item["data-rent"].to_f }
    assert_equal rents.sort, rents

    first(".sort-item .toggle-collapse").click
    assert_selector ".sort-item:first-child .description .show"
    assert_text offers(:tworooms).description
    assert_selector ".sort-item .description .show", count: 1
  end

  test "listing titles open the owner page only for locally recognized items" do
    offer = offers(:tworooms)
    visit owner_show_offer_path(offer, token: offer.owner_show_token)
    find("a.navbar-brand").click
    click_link offer.title, href: offer_path(offer)
    assert_current_path offer_path(offer)
    assert_selector "#edit-item"

    visit requests_path
    request = requests(:need_room)
    click_link request.title, href: request_path(request)
    assert_current_path request_path(request)
    assert_selector '#reply'

    page.execute_script("localStorage.setItem(arguments[0], arguments[1])", "request-#{request.id}", request.owner_show_token)
    refresh
    assert_selector "#edit-item"
    assert_current_path request_path(request)
    assert_nil page.evaluate_script("localStorage.getItem('request-#{request.id}')")
  end

  test "subscription controls are scoped to each listing type" do
    visit root_path
    within "#offers" do
      find(".subscription-toggle-button").click
      assert_selector ".subscription-email"
      assert_no_selector ".subscription-submit-button"
      find(".subscription-email").set("reader@example.org")
      assert_selector ".subscription-submit-button"
      assert_no_selector ".subscription-toggle-button"
      find(".subscription-email").set("", clear: :backspace)
      assert_no_selector ".subscription-submit-button"
      find(".subscription-toggle-button").click
      assert_no_selector ".subscription-email"
    end
    assert_selector "#requests .subscription-toggle-button"
  end
end
