class MembersController < ApplicationController
  before_action :set_member, only: [ :update, :destroy ]

  def index
    authorize User, :index?
    @members = policy_scope(User).ordered
    @member = User.new(role: :member)
  end

  def new
    redirect_to members_path
  end

  # Invite a member by creating their account with a temporary password.
  def create
    authorize User, :create?
    @temporary_password = SecureRandom.alphanumeric(12)
    @member = current_organization.users.new(member_params)
    @member.password = @temporary_password

    if @member.save
      log_activity(action: "created", description: "invited #{@member.display_name} to the team")
      redirect_to members_path, notice: "#{@member.display_name} added. Temporary password: #{@temporary_password}"
    else
      @members = policy_scope(User).ordered
      render :index, status: :unprocessable_entity
    end
  end

  def update
    authorize @member
    if @member.update(role: params.require(:user).permit(:role)[:role])
      redirect_to members_path, notice: "#{@member.display_name}'s role updated."
    else
      redirect_to members_path, alert: "Could not update role."
    end
  end

  def destroy
    authorize @member
    @member.destroy
    redirect_to members_path, notice: "Member removed."
  end

  private

  def set_member
    @member = policy_scope(User).find(params[:id])
  end

  def member_params
    params.require(:user).permit(:name, :email, :role)
  end
end
