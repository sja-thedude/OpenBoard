class TaskLabelsController < ApplicationController
  def create
    @task = policy_scope(Task).find(params[:task_id])
    @label = current_organization.labels.find(params[:label_id])
    @task_label = @task.task_labels.find_or_initialize_by(label: @label)
    authorize @task_label
    @task_label.save
    respond_to do |format|
      format.turbo_stream { render turbo_stream: turbo_stream.replace("task_#{@task.id}_labels", partial: "tasks/labels", locals: { task: @task, available_labels: current_organization.labels.ordered }) }
      format.html { redirect_to task_path(@task) }
    end
  end

  def destroy
    @task_label = TaskLabel.joins(task: { column: { board: :project } })
                           .where(projects: { organization_id: current_organization.id }).find(params[:id])
    authorize @task_label
    @task = @task_label.task
    @task_label.destroy
    respond_to do |format|
      format.turbo_stream { render turbo_stream: turbo_stream.replace("task_#{@task.id}_labels", partial: "tasks/labels", locals: { task: @task, available_labels: current_organization.labels.ordered }) }
      format.html { redirect_to task_path(@task) }
    end
  end
end
