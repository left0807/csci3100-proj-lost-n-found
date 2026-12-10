class AddVerificationToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :verified, :boolean, null: false, default: true
    add_column :users, :verification_code, :string
  end
end
