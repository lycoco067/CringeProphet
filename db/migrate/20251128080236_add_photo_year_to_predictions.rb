class AddPhotoYearToPredictions < ActiveRecord::Migration[8.1]
  def change
    add_column :predictions, :photo_year, :integer
  end
end
