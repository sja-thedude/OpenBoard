# frozen_string_literal: true

class ProjectPolicy < ApplicationPolicy
  def create?
    manager?
  end

  def update?
    manager?
  end

  def destroy?
    admin?
  end

  def archive?
    manager?
  end

  def unarchive?
    manager?
  end

  def settings?
    manager?
  end

  class Scope < Scope
    def resolve
      scope.where(organization_id: user.organization_id)
    end
  end
end
