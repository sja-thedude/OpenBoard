class CreateActivities < ActiveRecord::Migration[7.2]
  def change
    create_table :activities do |t|
      t.string :action, null: false
      t.string :description
      t.references :user, null: false, foreign_key: true
      t.references :project, null: true, foreign_key: true
      t.references :task, null: true, foreign_key: true

      t.timestamps
    end
  end
end
