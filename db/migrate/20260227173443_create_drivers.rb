# frozen_string_literal: true

class CreateDrivers < ActiveRecord::Migration[8.1]
  def change
    create_table :drivers do |t|
      t.integer :number
      t.string :full_name
      t.string :name_acronym
      t.string :headshot_url
      t.references :team, null: false, foreign_key: true

      t.timestamps
    end
  end
end
