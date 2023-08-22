class CreateSearchHistory < ActiveRecord::Migration[6.0]
  def change
    create_table :search_histories do |t|
      t.string :search_query
      t.datetime :searched_at
    end
  end
end
