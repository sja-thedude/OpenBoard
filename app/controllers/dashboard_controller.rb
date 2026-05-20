class DashboardController < ApplicationController
  def show
    my_tasks = policy_scope(Task).where(assignee: current_user).includes(:project, :labels, column: :board)
    @my_tasks = my_tasks.where.not(status: :done).order(Arel.sql("due_date IS NULL, due_date ASC")).limit(12)
    @overdue_tasks = my_tasks.overdue.order(:due_date)
    @projects = current_organization.projects.active.ordered
    @activities = Activity.where(user_id: current_organization.user_ids)
                          .includes(:user, :project, :task).recent.limit(15)
    @stats = {
      open_tasks: policy_scope(Task).where(assignee: current_user).where.not(status: :done).count,
      overdue: @overdue_tasks.count,
      projects: @projects.count,
      completed: policy_scope(Task).where(assignee: current_user, status: :done).count
    }
  end
end
