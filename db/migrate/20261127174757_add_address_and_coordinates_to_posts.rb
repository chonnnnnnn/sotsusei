class AddAddressAndCoordinatesToPosts < ActiveRecord::Migration[7.2]
  def change
    add_column :posts, :address, :string
    add_column :posts, :latitude, :decimal, precision: 10, scale: 7
    add_column :posts, :longitude, :decimal, precision: 10, scale: 7
  end
end
