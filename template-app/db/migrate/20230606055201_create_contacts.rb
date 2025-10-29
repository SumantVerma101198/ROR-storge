class CreateContacts < ActiveRecord::Migration[6.0]
  def change
    create_table :contacts do |t|
      t.string :full_name
      t.string :email
      t.string :contact_number
      t.string :subject
      t.text :details

      t.timestamps
    end
  end
end
