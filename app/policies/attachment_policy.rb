# frozen_string_literal: true

class AttachmentPolicy < ApplicationPolicy
  def destroy?
    owner? || manager?
  end
end
