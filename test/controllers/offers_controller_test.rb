require 'test_helper'

class OffersControllerTest < ActionDispatch::IntegrationTest
  include ActiveJob::TestHelper

  test 'invalid offer returns the form to Turbo' do
    post offers_path, params: { offer: { title: 'Incomplete listing' } },
         headers: { 'Accept' => 'text/vnd.turbo-stream.html, text/html' }

    assert_response :unprocessable_content
    assert_equal 'text/html', response.media_type
    assert_select 'textarea#offer_title', text: 'Incomplete listing'
  end

  test 'editing a listing preserves the owner email' do
    item = offers(:tworooms)
    original_email = item.email
    patch offer_url(item, token: item.owner_show_token),
          params: { offer: { title: 'Updated title', email: 'changed@example.org' } }

    assert_response :see_other
    assert_equal 'Updated title', item.reload.title
    assert_equal original_email, item.email
  end

  test 'should get index' do
    get offers_url
    assert_response :success
    assert_select 'table.offer-specifics', 1
  end

  test 'unlocking offer sends notifications to subscribers' do
    offer = offers(:roommate_wanted)
    assert_not offer.email_confirmed?
    num_subscribers = Subscription.offers.confirmed.count
    assert num_subscribers > 0
    assert_enqueued_jobs num_subscribers, only: NotifySubscriberJob do
      get owner_show_offer_url(offer, token: offer.owner_show_token)
    end
    assert_no_enqueued_jobs only: NotifySubscriberJob do
      get owner_show_offer_url(offer, token: offer.owner_show_token)
    end
    assert_difference 'ActionMailer::Base.deliveries.size', num_subscribers do
      perform_enqueued_jobs only: NotifySubscriberJob
    end
    assert offer.reload.email_confirmed?
  end

end
