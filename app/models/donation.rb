class Donation < ApplicationRecord
  belongs_to :campaign
  belongs_to :user, optional: true
  belongs_to :subscription, optional: true
  has_one :receipt, dependent: :destroy

  enum :status, { pending: 0, succeeded: 1, failed: 2, refunded: 3 }
  enum :donation_type, { one_time: 0, recurring: 1 }

  validates :amount_cents, numericality: { greater_than_or_equal_to: 100 }
  validates :donor_name, :donor_email, presence: true
  validates :donor_email, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :currency, presence: true

  scope :succeeded, -> { where(status: :succeeded) }
  scope :recent, -> { order(created_at: :desc) }

  def amount_dollars
    amount_cents / 100.0
  end

  def display_donor_name
    anonymous? ? "Anonymous" : donor_name
  end

  def recurring?
    donation_type == "recurring"
  end
end
