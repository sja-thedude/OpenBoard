class ColumnsController < ApplicationController
  before_action :set_board, only: [ :create ]
  before_action :set_column, only: [ :update, :destroy ]

  def create
    @column = @board.columns.new(column_params)
    @column.position = @board.columns.maximum(:position).to_i + 1
    authorize @column
    if @column.save
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to board_path(@board) }
      end
    else
      redirect_to board_path(@board), alert: "Could not add column."
    end
  end

  def update
    authorize @column
    if @column.update(column_params)
      respond_to do |format|
        format.turbo_stream { render turbo_stream: turbo_stream.replace("column_#{@column.id}_title", partial: "columns/title", locals: { column: @column }) }
        format.html { redirect_to board_path(@column.board) }
      end
    else
      head :unprocessable_entity
    end
  end

  def destroy
    authorize @column
    board = @column.board
    @column.destroy
    respond_to do |format|
      format.turbo_stream { render turbo_stream: turbo_stream.remove("column_#{@column.id}") }
      format.html { redirect_to board_path(board) }
    end
  end

  # Reorder columns within a board. Expects params[:column_ids] = [ids...]
  def reorder
    ids = Array(params[:column_ids]).map(&:to_i)
    columns = policy_scope(Column).where(id: ids)
    authorize columns.first || Column.new, :reorder? if columns.any?
    Column.transaction do
      ids.each_with_index do |id, index|
        columns.detect { |c| c.id == id }&.update_columns(position: index)
      end
    end
    head :ok
  end

  private

  def set_board
    @board = Board.joins(:project).where(projects: { organization_id: current_organization.id }).find(params[:board_id])
  end

  def set_column
    @column = policy_scope(Column).find(params[:id])
  end

  def column_params
    params.require(:column).permit(:name)
  end
end
