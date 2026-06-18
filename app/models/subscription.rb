class Subscription < ApplicationRecord
  belongs_to :user, optional: true
  belongs_to :campaign
  has_many :donations, dependent: :nullify

  enum :status, { active: 0, canceled: 1, past_due: 2 }
  enum :interval, { month: 0 }

  validates :stripe_subscription_id, :stripe_customer_id, presence: true
  validates :stripe_subscription_id, uniqueness: true
  validates :amount_cents, numericality: { greater_than: 0 }
  validates :donor_name, :donor_email, presence: true
  validates :donor_email, format: { with: URI::MailTo::EMAIL_REGEXP }

  scope :active_subscriptions, -> { where(status: :active) }
  scope :for_email, ->(email) { where(donor_email: email) }

  def amount_dollars
    amount_cents / 100.0
  end
end
