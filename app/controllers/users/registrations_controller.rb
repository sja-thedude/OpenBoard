module Users
  class RegistrationsController < Devise::RegistrationsController
    # On sign up the user also creates (and becomes admin of) an organization.
    def create
      build_resource(sign_up_params.except(:organization_name))

      organization = Organization.new(name: organization_name)
      resource.organization = organization
      resource.role = :admin

      ActiveRecord::Base.transaction do
        organization.save!
        resource.save!
      end

      if resource.persisted?
        seed_starter_content(organization, resource)
        sign_up(resource_name, resource)
        respond_with resource, location: after_sign_up_path_for(resource)
      else
        clean_up_passwords resource
        set_minimum_password_length
        respond_with resource
      end
    rescue ActiveRecord::RecordInvalid
      clean_up_passwords resource
      set_minimum_password_length
      # Surface organization errors alongside the user form.
      organization.errors.full_messages.each { |m| resource.errors.add(:base, m) } if defined?(organization)
      render :new, status: :unprocessable_entity
    end

    protected

    def organization_name
      name = params.dig(:user, :organization_name).to_s.strip
      name.presence || "#{params.dig(:user, :name).presence || 'My'} Workspace"
    end

    def after_sign_up_path_for(_resource)
      dashboard_path
    end

    def seed_starter_content(organization, user)
      project = organization.projects.create!(name: "Getting Started", description: "Your first project — explore the board and create tasks.")
      board = project.boards.first
      column = board.columns.first
      column.tasks.create!(title: "Welcome to OpenBoard 👋", description: "Drag me between columns, click to open details.", assignee: user, priority: :medium)
      Activity.create!(action: "created", description: "created the workspace", user: user, project: project)
    end
  end
end
