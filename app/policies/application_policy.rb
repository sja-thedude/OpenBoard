# frozen_string_literal: true

class ApplicationPolicy
  attr_reader :user, :record

  def initialize(user, record)
    @user = user
    @record = record
  end

  def index?
    member?
  end

  def show?
    member?
  end

  def create?
    member?
  end

  def new?
    create?
  end

  def update?
    member?
  end

  def edit?
    update?
  end

  def destroy?
    manager?
  end

  private

  # Signed in and the record belongs to the user's organization.
  def member?
    user.present? && same_organization?
  end

  def manager?
    member? && user.can_manage?
  end

  def admin?
    member? && user.admin?
  end

  def owner?
    member? && record.respond_to?(:user_id) && record.user_id == user.id
  end

  def same_organization?
    return true unless record.is_a?(ApplicationRecord)

    org = record_organization
    org.nil? || org.id == user.organization_id
  end

  def record_organization
    case record
    when Organization then record
    else record.try(:organization)
    end
  end

  class Scope
    def initialize(user, scope)
      @user = user
      @scope = scope
    end

    def resolve
      raise NoMethodError, "You must define #resolve in #{self.class}"
    end

    private

    attr_reader :user, :scope
  end
end
