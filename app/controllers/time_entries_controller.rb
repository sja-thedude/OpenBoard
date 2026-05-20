class TimeEntriesController < ApplicationController
  def create
    @task = policy_scope(Task).find(params[:task_id])
    @time_entry = @task.time_entries.new(time_entry_params.merge(user: current_user))
    authorize @time_entry
    if @time_entry.save
      log_activity(action: "logged_time", description: "logged #{@time_entry.hours}h", task: @task)
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to task_path(@task) }
      end
    else
      redirect_to task_path(@task), alert: @time_entry.errors.full_messages.to_sentence
    end
  end

  def destroy
    @time_entry = TimeEntry.joins(task: { column: { board: :project } })
                           .where(projects: { organization_id: current_organization.id }).find(params[:id])
    authorize @time_entry
    @task = @time_entry.task
    @time_entry.destroy
    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: [
          turbo_stream.remove("time_entry_#{@time_entry.id}"),
          turbo_stream.update("time_total", partial: "time_entries/total", locals: { task: @task })
        ]
      end
      format.html { redirect_to task_path(@task) }
    end
  end

  private

  def time_entry_params
    params.require(:time_entry).permit(:hours, :description, :date)
  end
end
