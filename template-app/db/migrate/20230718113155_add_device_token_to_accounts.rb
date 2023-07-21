class AddDeviceTokenToAccounts < ActiveRecord::Migration[6.0]
  def change
    add_column :accounts, :device_token, :string
  end
end
