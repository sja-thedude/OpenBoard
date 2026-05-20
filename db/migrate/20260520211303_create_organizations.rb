class CreateOrganizations < ActiveRecord::Migration[7.2]
  def change
    create_table :organizations do |t|
      t.string :name, null: false
      t.string :slug, null: false
      t.integer :plan, null: false, default: 0 # free: 0, pro: 1, enterprise: 2

      t.timestamps
    end

    add_index :organizations, :slug, unique: true
  end
end
