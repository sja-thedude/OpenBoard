class OrganizationsController < ApplicationController
  before_action :set_organization

  def show
    authorize @organization
    @members = @organization.users.ordered
    @stats = {
      members: @organization.users.count,
      projects: @organization.projects.count,
      tasks: @organization.tasks.count
    }
  end

  def edit
    authorize @organization
  end

  def update
    authorize @organization
    if @organization.update(organization_params)
      redirect_to organization_path, notice: "Organization updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def set_organization
    @organization = current_organization
  end

  def organization_params
    params.require(:organization).permit(:name, :plan)
  end
end
