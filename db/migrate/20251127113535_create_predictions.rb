class CreatePredictions < ActiveRecord::Migration[8.1]
  def change
    create_table :predictions do |t|
      t.integer :age, null: false
      t.string :country, null: false
      t.integer :birth_year
      t.text :result_text
      t.integer :cringe_score
      t.integer :status, default: 0, null: false
      t.integer :grade
      t.string :locale, default: "ko"

      t.timestamps
    end

    add_index :predictions, :status
    add_index :predictions, :created_at
  end
end
