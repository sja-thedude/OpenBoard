# frozen_string_literal: true

class CommentPolicy < ApplicationPolicy
  # Authors can delete their own comments; managers can delete any.
  def destroy?
    owner? || manager?
  end
end
