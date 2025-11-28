class CreateCountries < ActiveRecord::Migration[8.1]
  def change
    create_table :countries do |t|
      t.string :code
      t.string :name_ko
      t.string :name_en
      t.string :flag
      t.string :locale

      t.timestamps
    end
    add_index :countries, :code, unique: true
    add_index :countries, :locale
  end
end
