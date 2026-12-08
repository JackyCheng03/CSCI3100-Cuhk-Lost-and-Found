class AllowNullOnOptionalReferences < ActiveRecord::Migration[8.1]
  def change
    change_column_null :users, :organization_id, true
    change_column_null :items, :user_id, true
  end
end
