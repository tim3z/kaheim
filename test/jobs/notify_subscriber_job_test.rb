require 'test_helper'

class NotifySubscriberJobTest < ActiveJob::TestCase
  test 'skips subscribers removed before delivery' do
    subscriber = subscriptions(:offer_subscriber)
    NotifySubscriberJob.perform_later(offers(:tworooms), subscriber)
    subscriber.destroy!

    assert_no_difference 'ActionMailer::Base.deliveries.size' do
      perform_enqueued_jobs
    end
  end

  test 'rechecks listing privacy before delivery' do
    offer = offers(:tworooms)
    NotifySubscriberJob.perform_later(offer, subscriptions(:offer_subscriber))
    offer.update!(is_public: false)

    assert_no_difference 'ActionMailer::Base.deliveries.size' do
      perform_enqueued_jobs
    end
  end
end
