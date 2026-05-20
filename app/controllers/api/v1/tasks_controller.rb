module Api
  module V1
    class TasksController < BaseController
      def index
        tasks = policy_scope(Task).includes(:assignee, :labels)
        tasks = tasks.where(assignee_id: current_user.id) if params[:assigned_to_me] == "true"
        tasks = tasks.where(status: params[:status]) if params[:status].present?
        render json: { tasks: tasks.map { |t| task_json(t) } }
      end

      def show
        task = policy_scope(Task).find(params[:id])
        authorize task
        render json: task_json(task, detailed: true)
      end

      def update
        task = policy_scope(Task).find(params[:id])
        authorize task
        if task.update(task_params)
          render json: task_json(task, detailed: true)
        else
          render json: { errors: task.errors.full_messages }, status: :unprocessable_entity
        end
      end

      private

      def task_params
        params.require(:task).permit(:title, :description, :priority, :status, :due_date, :assignee_id, :column_id)
      end

      def task_json(task, detailed: false)
        base = {
          id: task.id,
          title: task.title,
          priority: task.priority,
          status: task.status,
          due_date: task.due_date,
          column_id: task.column_id,
          project_id: task.project&.id,
          assignee: task.assignee && { id: task.assignee.id, name: task.assignee.display_name },
          labels: task.labels.map { |l| { id: l.id, name: l.name, color: l.color } }
        }
        if detailed
          base.merge!(
            description: task.description,
            total_hours: task.total_hours,
            comments: task.comments.ordered.map { |c| { id: c.id, body: c.body, user: c.user.display_name, created_at: c.created_at } }
          )
        end
        base
      end
    end
  end
end
