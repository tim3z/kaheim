class CreateHistoryItemJob < ApplicationJob
  def perform
    HistoryItem.create!(
      offers_count: Offer.visible_for(nil, Offer).count,
      requests_count: Request.visible_for(nil, Request).count
    )
  end
end
