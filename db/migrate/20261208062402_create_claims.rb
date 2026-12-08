class CreateClaims < ActiveRecord::Migration[8.1]
  def change
    create_table :claims do |t|
      t.references :item, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.text :proof_description
      t.string :contact_details
      t.string :status
      t.datetime :resolved_at

      t.timestamps
    end
  end
end
