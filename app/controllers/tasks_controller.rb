class TasksController < ApplicationController
  before_action :set_column, only: [ :create ]
  before_action :set_task, only: [ :show, :update, :destroy, :move ]

  def create
    @task = @column.tasks.new(task_params)
    @task.position = @column.tasks.maximum(:position).to_i + 1
    authorize @task
    if @task.save
      log_activity(action: "created", description: "created task #{@task.title}", task: @task)
      notify_assignee(@task)
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to board_path(@column.board) }
      end
    else
      respond_to do |format|
        format.turbo_stream do
          render turbo_stream: turbo_stream.replace("add_task_#{@column.id}", partial: "columns/add_task", locals: { column: @column }),
                 status: :unprocessable_entity
        end
        format.html { redirect_to board_path(@column.board), alert: "Task title can't be blank." }
      end
    end
  end

  def show
    authorize @task
    @comment = Comment.new
    @time_entry = TimeEntry.new
    @activities = @task.activities.includes(:user).recent.limit(30)
    @available_labels = current_organization.labels.ordered
  end

  def update
    authorize @task
    previous_assignee_id = @task.assignee_id
    if @task.update(task_params)
      log_activity(action: "updated", description: "updated task #{@task.title}", task: @task)
      notify_assignee(@task) if @task.assignee_id.present? && @task.assignee_id != previous_assignee_id
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to task_path(@task) }
      end
    else
      respond_to do |format|
        format.turbo_stream do
          render turbo_stream: turbo_stream.replace("task_form_#{@task.id}", partial: "tasks/form", locals: { task: @task }),
                 status: :unprocessable_entity
        end
        format.html { redirect_to task_path(@task), alert: @task.errors.full_messages.to_sentence }
      end
    end
  end

  def destroy
    authorize @task
    board = @task.board
    @task.destroy
    respond_to do |format|
      format.turbo_stream { render turbo_stream: [ turbo_stream.remove("task_card_#{@task.id}"), turbo_stream.update("modal", "") ] }
      format.html { redirect_to board_path(board), notice: "Task deleted." }
    end
  end

  # Drag-and-drop: move task to a column and reorder.
  def move
    authorize @task, :move?
    target_column = policy_scope(Column).find(params[:column_id])
    old_column = @task.column
    @task.column = target_column
    apply_status_for_column(@task, target_column)
    @task.save!

    target_column.reorder_tasks!(Array(params[:task_ids])) if params[:task_ids].present?
    log_activity(action: "moved", description: "moved #{@task.title} to #{target_column.name}", task: @task) if old_column.id != target_column.id

    head :ok
  end

  private

  def set_column
    @column = policy_scope(Column).find(params[:column_id])
  end

  def set_task
    @task = policy_scope(Task).find(params[:id])
  end

  def task_params
    params.require(:task).permit(:title, :description, :priority, :status, :due_date, :assignee_id)
  end

  def notify_assignee(task)
    return if task.assignee_id.blank?

    notify(task.assignee, message: "#{current_user.display_name} assigned you to “#{task.title}”", link: task_path(task))
    log_activity(action: "assigned", description: "assigned #{task.assignee.display_name}", task: task)
  end

  def apply_status_for_column(task, column)
    if column.name.casecmp?("done")
      task.status = :done
    elsif task.done?
      task.status = :in_progress
    end
  end
end
