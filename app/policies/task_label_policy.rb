# frozen_string_literal: true

class TaskLabelPolicy < ApplicationPolicy
  def destroy?
    member?
  end
end
