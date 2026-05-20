class CreateTimeEntries < ActiveRecord::Migration[7.2]
  def change
    create_table :time_entries do |t|
      t.decimal :hours, precision: 6, scale: 2, null: false, default: 0
      t.text :description
      t.references :task, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.date :date, null: false

      t.timestamps
    end
  end
end
