class AddHiddenToDocuments < ActiveRecord::Migration[6.0]
  def change
    add_column :documents, :hidden, :boolean, default: false
  end
end
