class AddLabelsToEvents < ActiveRecord::Migration[6.0]
  def change
  	add_column :bx_block_settings_events, :labels, :string, array: true, default: []
  end
end
