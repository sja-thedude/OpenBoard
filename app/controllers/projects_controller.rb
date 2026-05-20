class ProjectsController < ApplicationController
  before_action :set_project, only: [ :show, :edit, :update, :destroy, :archive, :unarchive ]

  def index
    @projects = policy_scope(Project).ordered
    @active_projects = @projects.active
    @archived_projects = @projects.archived
  end

  def show
    authorize @project
    @boards = @project.boards.order(:created_at)
    @board = @boards.first
  end

  def new
    @project = current_organization.projects.new
    authorize @project
  end

  def create
    @project = current_organization.projects.new(project_params)
    authorize @project
    if @project.save
      log_activity(action: "created", description: "created project #{@project.name}", project: @project)
      redirect_to @project, notice: "Project created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize @project
  end

  def update
    authorize @project
    if @project.update(project_params)
      redirect_to @project, notice: "Project updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize @project
    @project.destroy
    redirect_to projects_path, notice: "Project deleted."
  end

  def archive
    authorize @project, :archive?
    @project.archived!
    log_activity(action: "archived", description: "archived project #{@project.name}", project: @project)
    redirect_to project_path(@project), notice: "Project archived."
  end

  def unarchive
    authorize @project, :unarchive?
    @project.active!
    redirect_to project_path(@project), notice: "Project restored."
  end

  private

  def set_project
    @project = policy_scope(Project).find(params[:id])
  end

  def project_params
    params.require(:project).permit(:name, :description, :status)
  end
end
