# frozen_string_literal: true

class TimeEntryPolicy < ApplicationPolicy
  def destroy?
    owner? || manager?
  end
end
