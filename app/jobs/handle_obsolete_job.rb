class HandleObsoleteJob < ApplicationJob
  def perform
    [Offer, Request].each do |model|
      model.outdated.find_each do |item|
        reactivator = item.item_reactivator
        if reactivator.nil?
          reactivator = ItemReactivator.create!(item: item)
          ItemMailer.reactivate_item_mail(item, reactivator.token).deliver_now unless item.blocked?
        elsif reactivator.created_at < 100.days.ago
          item.destroy!
        end
      end
    end
  end
end
