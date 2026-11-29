class AddAddressAndCoordinatesToPosts < ActiveRecord::Migration[7.2]
  def change
    change_table :posts, bulk: true do |t|
      t.string :address
      t.decimal :latitude, precision: 10, scale: 7
      t.decimal :longitude, precision: 10, scale: 7
    end
  end
end
