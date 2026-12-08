class CreateOrganizations < ActiveRecord::Migration[8.1]
  def change
    create_table :organizations do |t|
      t.string :name
      t.string :code
      t.string :location
      t.string :contact_info

      t.timestamps
    end
  end
end
