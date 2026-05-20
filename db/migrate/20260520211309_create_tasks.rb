class CreateTasks < ActiveRecord::Migration[7.2]
  def change
    create_table :tasks do |t|
      t.string :title, null: false
      t.text :description
      t.integer :priority, null: false, default: 1 # low: 0, medium: 1, high: 2, urgent: 3
      t.integer :status, null: false, default: 0    # todo: 0, in_progress: 1, in_review: 2, done: 3
      t.date :due_date
      t.integer :position, null: false, default: 0
      t.references :column, null: false, foreign_key: true
      t.references :assignee, foreign_key: { to_table: :users }, null: true

      t.timestamps
    end
  end
end
