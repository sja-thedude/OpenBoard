class AttachmentsController < ApplicationController
  def create
    @task = policy_scope(Task).find(params[:task_id])
    @attachment = @task.attachments.new(user: current_user, file: params.dig(:attachment, :file))
    authorize @attachment
    if @attachment.save
      log_activity(action: "attached", description: "attached #{@attachment.filename}", task: @task)
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to task_path(@task) }
      end
    else
      redirect_to task_path(@task), alert: "Please choose a file to upload."
    end
  end

  def destroy
    @attachment = Attachment.joins(task: { column: { board: :project } })
                            .where(projects: { organization_id: current_organization.id }).find(params[:id])
    authorize @attachment
    @task = @attachment.task
    @attachment.destroy
    respond_to do |format|
      format.turbo_stream { render turbo_stream: turbo_stream.remove("attachment_#{@attachment.id}") }
      format.html { redirect_to task_path(@task) }
    end
  end
end
