class CreateBxBlockSettingsEvents < ActiveRecord::Migration[6.0]
  def change
    create_table :bx_block_settings_events do |t|
      t.string :name
      t.date :start_date
      t.datetime :start_time
      t.integer :privacy
      t.integer :category
      t.string :location
      t.string :link
      t.text :details
      t.boolean :deleted, default: false
      t.timestamps
    end
  end
end
