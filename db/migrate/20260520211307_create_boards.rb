class CreateBoards < ActiveRecord::Migration[7.2]
  def change
    create_table :boards do |t|
      t.string :name, null: false
      t.integer :board_type, null: false, default: 0 # kanban: 0, list: 1
      t.references :project, null: false, foreign_key: true

      t.timestamps
    end
  end
end
