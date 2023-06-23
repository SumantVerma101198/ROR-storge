class Removecatgreffrompost < ActiveRecord::Migration[6.0]
  def change
    remove_reference :posts, :category, foreign_key: true, index: false
  end
end
