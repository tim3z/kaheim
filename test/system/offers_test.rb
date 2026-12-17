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
    assert page.evaluate_script("typeof window.jQuery === 'undefined'")

    find(".form-actions button.btn-outline-secondary").click
    assert_selector ".form-actions .fa-eye"
    refute offer.reload.is_public?

    dismiss_confirm { find(".form-actions button.btn-danger").click }
    assert Offer.exists?(offer.id)

    accept_confirm { find(".form-actions button.btn-danger").click }
    assert_current_path offers_path
    refute Offer.exists?(offer.id)
  end
end
