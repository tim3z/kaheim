require 'test_helper'

class RequestsControllerTest < ActionDispatch::IntegrationTest
  include ActiveJob::TestHelper

  test 'anonymous submissions require a CSRF token and accept the Turbo header' do
    ActionController::Base.with(allow_forgery_protection: true) do
      get new_request_path
      token = response.parsed_body.at_css('meta[name="csrf-token"]')['content']
      params = { request: { title: 'Room wanted', description: 'Looking for a room',
                            owner_name: 'Alex', email: 'alex@example.org', no_spam: '1' } }

      assert_no_difference 'Request.count' do
        post requests_path, params: params
        assert_response :unprocessable_content
      end

      post requests_path, params: params, headers: { 'X-CSRF-Token' => token }
      assert_redirected_to created_requests_path, status: :see_other
    end
  end

  test 'invalid request returns the form to Turbo' do
    post requests_path, params: { request: { title: 'Incomplete listing' } },
         headers: { 'Accept' => 'text/vnd.turbo-stream.html, text/html' }

    assert_response :unprocessable_content
    assert_equal 'text/html', response.media_type
    assert_select 'textarea#request_title', text: 'Incomplete listing'
  end

  test 'editing a listing preserves the owner email' do
    item = requests(:need_room)
    original_email = item.email
    patch request_url(item, token: item.owner_show_token),
          params: { request: { title: 'Updated title', email: 'changed@example.org' } }

    assert_response :see_other
    assert_equal 'Updated title', item.reload.title
    assert_equal original_email, item.email
  end

  test 'should get index' do
    get requests_url
    assert_response :success
    assert_select 'table.request-specifics', 1
  end

  test 'send notification when request is confirmed' do
    request = requests(:need_room2)
    assert_not request.email_confirmed?
    num_subscribers = Subscription.requests.confirmed.count
    assert num_subscribers > 0
    assert_enqueued_jobs num_subscribers, only: NotifySubscriberJob do
      get owner_show_request_url(request, token: request.owner_show_token)
    end
    assert_no_enqueued_jobs only: NotifySubscriberJob do
      get owner_show_request_url(request, token: request.owner_show_token)
    end
    assert_difference 'ActionMailer::Base.deliveries.size', num_subscribers do
      perform_enqueued_jobs only: NotifySubscriberJob
    end
    assert request.reload.email_confirmed?
  end

end
