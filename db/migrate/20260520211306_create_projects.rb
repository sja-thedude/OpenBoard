class CreateProjects < ActiveRecord::Migration[7.2]
  def change
    create_table :projects do |t|
      t.string :name, null: false
      t.text :description
      t.integer :status, null: false, default: 0 # active: 0, archived: 1
      t.references :organization, null: false, foreign_key: true

      t.timestamps
    end
  end
end
