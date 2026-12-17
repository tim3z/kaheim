require 'active_support/concern'

module Item
  extend ActiveSupport::Concern

  included do
    validates_presence_of :email, :owner_name
    attr_readonly :email

    has_many :answers, as: :item, dependent: :destroy
    has_one :item_reactivator, as: :item, dependent: :destroy

    scope :not_blocked, -> { where(blocked: false) }
    scope :blocked, -> { where(blocked: true) }
    scope :confirmed, -> { where.not(email_confirmed_at: nil) }
    scope :current, -> { where("#{table_name}.updated_at >= ?", outdating_date) }
    scope :outdated, -> { where("#{table_name}.updated_at < ?", outdating_date) }
    scope :is_public, -> { where(is_public: true) }
  end

  module ClassMethods
    def ransackable_attributes(_auth_object = nil)
      %w[title description from_date to_date gender is_public owner_name email
         blocked email_confirmed_at created_at updated_at]
    end

    def ransackable_associations(_auth_object = nil)
      []
    end

    def outdating_date
      31.days.ago
    end

    def visible_for(user = nil, scope)
      if user&.admin?
        scope.current
      else
        scope.current.not_blocked.confirmed.is_public
      end
    end
  end

  def current?
    updated_at >= self.class.outdating_date
  end

  def outdated?
    updated_at < self.class.outdating_date
  end

  def visible?
    !blocked && email_confirmed? && current?
  end

  def email_confirmed?
    !email_confirmed_at.nil?
  end

  def confirm_email!
    update!(email_confirmed_at: Time.now)
  end

  def confirm_and_notify_subscribers!
    with_lock do
      next false if email_confirmed?

      confirm_email!
      if is_public? && visible?
        subscribers = is_a?(Offer) ? Subscription.offers : Subscription.requests
        subscribers.confirmed.find_each do |subscriber|
          NotifySubscriberJob.perform_later(self, subscriber)
        end
      end
      true
    end
  end

  def get_or_create_reactivator
    return item_reactivator if item_reactivator
    ItemReactivator.create! item: self
  end

  def unblock!
    update!(blocked: false)
  end

  def block!
    update!(blocked: true)
  end

  def owner_show_token
    self.to_sgid(expires_in: nil, for: :owner).to_s
  end
end
