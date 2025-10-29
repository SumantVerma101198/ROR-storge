class Addfieldtopost < ActiveRecord::Migration[6.0]
  def change
    add_column :posts, :mention, :string
  end
end
