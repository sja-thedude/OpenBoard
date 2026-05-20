class LabelsController < ApplicationController
  before_action :set_label, only: [ :edit, :update, :destroy ]

  def index
    @labels = policy_scope(Label).ordered
    @label = current_organization.labels.new(color: Label::DEFAULT_COLOR)
  end

  def new
    redirect_to labels_path
  end

  def create
    @label = current_organization.labels.new(label_params)
    authorize @label
    if @label.save
      redirect_to labels_path, notice: "Label created."
    else
      @labels = policy_scope(Label).ordered
      render :index, status: :unprocessable_entity
    end
  end

  def edit
    authorize @label
  end

  def update
    authorize @label
    if @label.update(label_params)
      redirect_to labels_path, notice: "Label updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize @label
    @label.destroy
    redirect_to labels_path, notice: "Label deleted."
  end

  private

  def set_label
    @label = policy_scope(Label).find(params[:id])
  end

  def label_params
    params.require(:label).permit(:name, :color)
  end
end
