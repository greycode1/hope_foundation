class Campaign < ApplicationRecord
  has_one_attached :image
  has_many :donations, dependent: :restrict_with_exception
  has_many :subscriptions, dependent: :restrict_with_exception

  enum :status, { draft: 0, active: 1, completed: 2, archived: 3 }

  validates :title, :description, :slug, presence: true
  validates :slug, uniqueness: true, format: { with: /\A[a-z0-9]+(?:-[a-z0-9]+)*\z/ }
  validates :goal_cents, numericality: { greater_than: 0 }
  validate :ends_at_in_future, on: :create

  before_validation :generate_slug, if: -> { slug.blank? && title.present? }

  scope :published, -> { where(status: [ :active, :completed ]) }
  scope :featured, -> { published.order(created_at: :desc) }

  def raised_cents
    donations.succeeded.sum(:amount_cents)
  end

  def progress_percentage
    return 0 if goal_cents.zero?

    [ (raised_cents.to_f / goal_cents * 100).round, 100 ].min
  end

  def to_param
    slug
  end

  def self.friendly_find(param)
    find_by!(slug: param)
  rescue ActiveRecord::RecordNotFound
    find(param)
  end

  private

  def generate_slug
    return if slug.present?

    base = title.to_s.parameterize
    candidate = base
    counter = 1

    while Campaign.exists?(slug: candidate)
      counter += 1
      candidate = "#{base}-#{counter}"
    end

    self.slug = candidate
  end

  def ends_at_in_future
    return if ends_at.blank?

    errors.add(:ends_at, "must be in the future") if ends_at <= Time.current
  end
end
