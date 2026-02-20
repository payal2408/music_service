class AddMediaTypeAndGenreToSongs < ActiveRecord::Migration[8.1]
  def change
    add_column :songs, :media_type, :string
    add_column :songs, :genre, :string
  end
end
