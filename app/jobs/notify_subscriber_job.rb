class NotifySubscriberJob < ApplicationJob
  discard_on ActiveJob::DeserializationError

  def perform(item, subscriber)
    return unless item.visible? && item.is_public? && subscriber.confirmed?
    return unless item.is_a?(Offer) ? subscriber.offers? : subscriber.requests?

    SubscriptionMailer.new_item_notification(item, subscriber).deliver_now
  end
end
