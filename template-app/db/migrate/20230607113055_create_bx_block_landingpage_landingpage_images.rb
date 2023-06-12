class CreateBxBlockLandingpageLandingpageImages < ActiveRecord::Migration[6.0]
  def change
    create_table :landingpage_images do |t|

      t.timestamps
    end
  end
end