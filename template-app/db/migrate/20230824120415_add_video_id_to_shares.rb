class AddVideoIdToShares < ActiveRecord::Migration[6.0]
  def change
    add_column :shares, :video_id, :integer
  end
end
