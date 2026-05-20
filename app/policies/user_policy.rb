# frozen_string_literal: true

# Authorizes organization member (team) management.
class UserPolicy < ApplicationPolicy
  def index?
    member?
  end

  def create?
    admin?
  end

  def new?
    create?
  end

  def update?
    admin?
  end

  def destroy?
    admin? && record.id != user.id
  end

  class Scope < Scope
    def resolve
      scope.where(organization_id: user.organization_id)
    end
  end
end
