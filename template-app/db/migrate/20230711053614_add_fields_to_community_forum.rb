class AddFieldsToCommunityForum < ActiveRecord::Migration[6.0]
  def change
    add_column :community_forums, :privacy, :boolean
    add_column :community_forums, :forum_category, :string
    add_column :community_forums, :labels_or_tags, :string
  end
end
