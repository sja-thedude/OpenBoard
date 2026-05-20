# frozen_string_literal: true

class LabelPolicy < ApplicationPolicy
  def create?
    manager?
  end

  def update?
    manager?
  end

  def destroy?
    manager?
  end

  class Scope < Scope
    def resolve
      scope.where(organization_id: user.organization_id)
    end
  end
end
