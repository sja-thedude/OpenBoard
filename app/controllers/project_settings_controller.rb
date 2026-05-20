class ProjectSettingsController < ApplicationController
  before_action :set_project

  def show
    authorize @project, :settings?
    @members = current_organization.users.ordered
    @labels = current_organization.labels.ordered
  end

  def update
    authorize @project, :update?
    if @project.update(project_params)
      redirect_to project_settings_path(@project), notice: "Project settings saved."
    else
      @members = current_organization.users.ordered
      @labels = current_organization.labels.ordered
      render :show, status: :unprocessable_entity
    end
  end

  private

  def set_project
    @project = policy_scope(Project).find(params[:project_id])
  end

  def project_params
    params.require(:project).permit(:name, :description, :status)
  end
end
