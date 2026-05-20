# frozen_string_literal: true

class TaskPolicy < ApplicationPolicy
  # Members can fully manage tasks within their organization.
  def destroy?
    member?
  end

  def move?
    member?
  end

  class Scope < Scope
    def resolve
      scope.joins(column: { board: :project })
           .where(projects: { organization_id: user.organization_id })
    end
  end
end
