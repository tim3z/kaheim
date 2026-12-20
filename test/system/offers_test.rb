require "application_system_test_case"

SimpleCov.command_name "test:system"

class OffersTest < ApplicationSystemTestCase

  test "title is shown" do
    offer = offers(:tworooms)
    visit offer_url(offer)
    assert_selector '.title', text: offer.title
  end

  test "owners can hide and delete an offer without jQuery" do
    offer = offers(:tworooms)
    visit owner_show_offer_path(offer, token: offer.owner_show_token)
    assert_current_path offer_path(offer)
    find("#edit-item").click
    assert_current_path edit_offer_path(offer)
    page.go_back
    assert_current_path offer_path(offer)
    assert page.evaluate_script("typeof window.jQuery === 'undefined'")

    find(".form-actions button.btn-outline-secondary").click
    assert_selector ".form-actions .fa-eye"
    refute offer.reload.is_public?
    refresh
    assert_current_path offer_path(offer)
    assert_selector ".form-actions .fa-eye"

    dismiss_confirm { find(".form-actions button.btn-danger").click }
    assert Offer.exists?(offer.id)

    accept_confirm { find(".form-actions button.btn-danger").click }
    assert_current_path offers_path
    refute Offer.exists?(offer.id)
  end
end
