# This migration comes from bx_block_mentions_tagging (originally 20210607140605)
class CreateBxBlockMentionstaggingTaggings < ActiveRecord::Migration[6.0]
  def change
    create_table :mentions_taggings do |t|
      t.references :taggable, polymorphic: true
      t.references :account, null: false, foreign_key: true
      t.timestamps
    end
  end
end
