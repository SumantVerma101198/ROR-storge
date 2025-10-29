class CreateBxBlockPostsReports < ActiveRecord::Migration[6.0]
  def change
    create_table :bx_block_posts_reports do |t|
      t.references :account, null: false, foreign_key: true
      t.references :post, null: false, foreign_key: true
      t.integer :reason

      t.timestamps
    end
  end
end
