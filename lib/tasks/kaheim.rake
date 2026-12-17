namespace :kaheim do
  desc 'sends out notifications for newly invisible items and deletes items too old'
  task handle_obsolete: :environment do
    HandleObsoleteJob.perform_now
  end

  desc 'creates new history item'
  task create_history_item: :environment do
    CreateHistoryItemJob.perform_now
  end

  desc 'sends out token mails to existing users'
  task send_token_mails: :environment do
    Offer.confirmed.find_each do |offer|
      send_token_mail offer
    end
    Request.confirmed.find_each do |request|
      send_token_mail request
    end
  end

  def send_token_mail item
    print "Sending mail to #{item.email}...\n"
    ItemMailer.send_token_mail(item).deliver_now
  end
end

