class CommentsController < ApplicationController
  def create
    @task = policy_scope(Task).find(params[:task_id])
    @comment = @task.comments.new(comment_params.merge(user: current_user))
    authorize @comment
    if @comment.save
      log_activity(action: "commented", description: "commented on #{@task.title}", task: @task)
      notify(@task.assignee, message: "#{current_user.display_name} commented on “#{@task.title}”", link: task_path(@task))
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to task_path(@task) }
      end
    else
      redirect_to task_path(@task), alert: "Comment cannot be blank."
    end
  end

  def destroy
    @comment = Comment.joins(task: { column: { board: :project } })
                      .where(projects: { organization_id: current_organization.id }).find(params[:id])
    authorize @comment
    @task = @comment.task
    @comment.destroy
    respond_to do |format|
      format.turbo_stream { render turbo_stream: turbo_stream.remove("comment_#{@comment.id}") }
      format.html { redirect_to task_path(@task) }
    end
  end

  private

  def comment_params
    params.require(:comment).permit(:body)
  end
end
