class Addsetlocationreftopost < ActiveRecord::Migration[6.0]
  def change
    add_reference :posts, :set_location, foreign_key: true
  end
end
