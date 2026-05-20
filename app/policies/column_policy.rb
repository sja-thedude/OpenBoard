# frozen_string_literal: true

class ColumnPolicy < ApplicationPolicy
  # Any member can add/rename columns and reorder; managers can delete.
  def reorder?
    member?
  end

  class Scope < Scope
    def resolve
      scope.joins(board: :project).where(projects: { organization_id: user.organization_id })
    end
  end
end
