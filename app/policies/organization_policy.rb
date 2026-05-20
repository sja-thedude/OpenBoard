# frozen_string_literal: true

class OrganizationPolicy < ApplicationPolicy
  def show?
    member?
  end

  def edit?
    admin?
  end

  def update?
    admin?
  end
end
