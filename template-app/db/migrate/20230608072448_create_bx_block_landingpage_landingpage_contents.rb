class CreateBxBlockLandingpageLandingpageContents < ActiveRecord::Migration[6.0]
  def change
    create_table :landingpage_contents do |t|
      t.string :name
      t.text :content
      t.timestamps
    end
  end
end
