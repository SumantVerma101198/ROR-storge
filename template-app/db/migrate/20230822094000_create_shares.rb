class CreateShares < ActiveRecord::Migration[6.0]
  def change
    create_table :shares do |t|
      t.integer :shared_to, foreign_key: true
      t.integer :document_id, foreign_key: true

      t.timestamps
    end
  end
end
