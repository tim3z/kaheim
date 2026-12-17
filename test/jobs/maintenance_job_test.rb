require 'test_helper'

class MaintenanceJobTest < ActiveJob::TestCase
  test 'daily history records public listing counts' do
    assert_difference 'HistoryItem.count', 1 do
      CreateHistoryItemJob.perform_now
    end
    history = HistoryItem.order(:created_at).last
    assert_equal Offer.visible_for(nil, Offer).count, history.offers_count
    assert_equal Request.visible_for(nil, Request).count, history.requests_count
  end

  test 'obsolete listings receive one reminder and expire after 100 days' do
    offer = offers(:tworooms)
    offer.update_column(:updated_at, 32.days.ago)

    assert_difference 'ActionMailer::Base.deliveries.size', 1 do
      HandleObsoleteJob.perform_now
      HandleObsoleteJob.perform_now
    end

    offer.reload.item_reactivator.update_column(:created_at, 101.days.ago)
    HandleObsoleteJob.perform_now
    assert_not Offer.exists?(offer.id)
    assert_not ItemReactivator.exists?(item: offer)
  end
end
