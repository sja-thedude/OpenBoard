class SearchController < ApplicationController
  def index
    @query = params[:q].to_s.strip
    return if @query.blank?

    like = "%#{@query}%"
    @tasks = policy_scope(Task)
             .where("tasks.title ILIKE :q OR tasks.description ILIKE :q", q: like)
             .includes(:project, :assignee).limit(25)
    @projects = policy_scope(Project)
                .where("projects.name ILIKE :q OR projects.description ILIKE :q", q: like)
                .ordered.limit(25)
    @comments = current_organization.comments
                                    .where("comments.body ILIKE :q", q: like)
                                    .includes(:user, :task).order(created_at: :desc).limit(25)
    @result_count = @tasks.size + @projects.size + @comments.size
  end
end
