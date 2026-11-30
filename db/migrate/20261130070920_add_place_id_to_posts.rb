class AddPlaceIdToPosts < ActiveRecord::Migration[7.2]
  def change
    add_column :posts, :place_id, :string
  end
end
