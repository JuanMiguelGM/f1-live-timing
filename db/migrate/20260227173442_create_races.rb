# frozen_string_literal: true

class CreateRaces < ActiveRecord::Migration[8.1]
  def change
    create_table :races do |t|
      t.integer :api_meeting_key
      t.string :name
      t.string :official_name
      t.date :start_date
      t.date :end_date
      t.references :season, null: false, foreign_key: true
      t.references :circuit, null: false, foreign_key: true

      t.timestamps
    end

    add_index :races, :api_meeting_key, unique: true
  end
end
