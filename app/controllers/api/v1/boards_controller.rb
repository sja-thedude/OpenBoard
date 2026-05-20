module Api
  module V1
    class BoardsController < BaseController
      def show
        board = Board.joins(:project).where(projects: { organization_id: current_organization.id }).find(params[:id])
        authorize board
        render json: {
          id: board.id,
          name: board.name,
          type: board.board_type,
          columns: board.columns.ordered.map do |column|
            {
              id: column.id,
              name: column.name,
              position: column.position,
              tasks: column.tasks.ordered.map { |t| task_json(t) }
            }
          end
        }
      end

      private

      def task_json(task)
        {
          id: task.id,
          title: task.title,
          priority: task.priority,
          status: task.status,
          due_date: task.due_date,
          position: task.position,
          assignee: task.assignee && { id: task.assignee.id, name: task.assignee.display_name }
        }
      end
    end
  end
end
