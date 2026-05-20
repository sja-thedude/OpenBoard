# frozen_string_literal: true

class NotificationPolicy < ApplicationPolicy
  def index?
    user.present?
  end

  def read?
    owner?
  end

  def read_all?
    user.present?
  end

  class Scope < Scope
    def resolve
      scope.where(user_id: user.id)
    end
  end
end
