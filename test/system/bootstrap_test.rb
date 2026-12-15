require "application_system_test_case"

class BootstrapTest < ApplicationSystemTestCase
  test "offer form supports localized dates, district search and gender selection" do
    visit new_offer_path(locale: :de)
    find("#offer_from_date").click
    find("[data-vc-date-btn]", exact_text: "15").click
    assert_match(/\A15\.\d{2}\.\d{4}\z/, find("#offer_from_date").value)

    find(".select2-selection").click
    find(".select2-search__field").set("Westst")
    find(".select2-results__option[aria-selected]", exact_text: "Weststadt").click
    assert_equal "Weststadt", find("#offer_district", visible: :all).value

    find("#gender-select-button").click
    find('.gender-select-item[data-gender="female"] a').click
    assert_equal "female", find("#offer_gender", visible: :all).value
  end

  test "request date picker uses ISO dates in English" do
    visit new_request_path(locale: :en)
    find("#request_from_date").click
    find("[data-vc-date-btn]", exact_text: "15").click
    assert_match(/\A\d{4}-\d{2}-15\z/, find("#request_from_date").value)
  end
end
