class CampaignPolicy < ApplicationPolicy
  def index?
    true
  end

  def show?
    record.active? || record.completed? || admin?
  end

  def create?
    admin?
  end

  def update?
    admin?
  end

  def destroy?
    admin?
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      if user&.admin?
        scope.all
      else
        scope.published
      end
    end
  end
end
