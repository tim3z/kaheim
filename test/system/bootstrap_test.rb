require "application_system_test_case"

class BootstrapTest < ApplicationSystemTestCase
  test "Turbo restores the offer form widgets after back navigation" do
    visit root_path(locale: :de)
    page.execute_script("window.navigationMarker = true")
    find("#offers a.btn-primary").click
    assert_selector "#offer_district", count: 1
    assert page.evaluate_script("window.navigationMarker === true")

    find("a.navbar-brand").click
    assert_selector "#offers"
    page.go_back

    find("#offer_district").click
    assert_selector "#district-options [role=group]", count: 6
    find("#offer_from_date").click
    assert_selector "[data-vc-date-btn]", exact_text: "15", count: 1
  end

  test "offer form supports localized dates, district search and gender selection" do
    visit new_offer_path(locale: :de)
    find("#offer_from_date").click
    find("[data-vc-date-btn]", exact_text: "15").click
    assert_match(/\A15\.\d{2}\.\d{4}\z/, find("#offer_from_date").value)

    district = find("#offer_district")
    height = district.native.rect.height
    district.set("Westst")
    find("#district-options [role=option]", exact_text: "Weststadt").click
    assert_equal "Weststadt", district.value
    assert_equal height, district.native.rect.height

    district.set("Durl")
    district.send_keys(:arrow_down, :tab)
    assert_equal "Durlach", district.value
    assert_no_selector "#offer_district:focus"

    district.set("Eigener Stadtteil")
    find("#gender-select-button").click
    assert_equal "Eigener Stadtteil", district.value
    find('.gender-select-item[data-gender="female"] a').click
    assert_equal "female", find("#offer_gender", visible: :all).value
  end

  test "request date picker uses ISO dates in English" do
    visit new_request_path(locale: :en)
    find("#request_title").set("Room")
    assert_selector ".title .input-group-text", exact_text: "136"
    find("#request_from_date").click
    find("[data-vc-date-btn]", exact_text: "15").click
    assert_match(/\A\d{4}-\d{2}-15\z/, find("#request_from_date").value)
  end
end
