class BoardsController < ApplicationController
  def show
    @board = Board.joins(:project).where(projects: { organization_id: current_organization.id }).find(params[:id])
    authorize @board
    @project = @board.project
    @columns = @board.columns.includes(tasks: [ :assignee, :labels ]).ordered
  end
end
