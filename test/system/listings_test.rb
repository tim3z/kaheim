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
