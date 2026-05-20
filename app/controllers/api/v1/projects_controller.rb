module Api
  module V1
    class ProjectsController < BaseController
      def index
        projects = policy_scope(Project).ordered
        render json: { projects: projects.map { |p| project_json(p) } }
      end

      def show
        project = policy_scope(Project).find(params[:id])
        authorize project
        render json: project_json(project).merge(
          boards: project.boards.map { |b| { id: b.id, name: b.name, type: b.board_type } }
        )
      end

      private

      def project_json(project)
        {
          id: project.id,
          name: project.name,
          description: project.description,
          status: project.status,
          progress: project.progress,
          created_at: project.created_at
        }
      end
    end
  end
end
