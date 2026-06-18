class DonationPolicy < ApplicationPolicy
  def create?
    record.campaign.active?
  end

  def show?
    admin? || owner?
  end

  def success?
    true
  end

  def index?
    admin? || user.present?
  end

  private

  def owner?
    user.present? && record.user_id == user.id
  end
end
