class AddTermsandConditionToAccounts < ActiveRecord::Migration[6.0]
  def change
    add_column :accounts,:terms_and_condition, :boolean, default: false
  end
end
