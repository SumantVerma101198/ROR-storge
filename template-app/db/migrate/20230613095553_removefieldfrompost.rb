class Removefieldfrompost < ActiveRecord::Migration[6.0]
  def change
    remove_column :posts, :name, :string
    remove_column :posts, :description, :string
    remove_column :posts, :location, :string
  end
end
