# frozen_string_literal: true

class CreateCircuits < ActiveRecord::Migration[8.1]
  def change
    create_table :circuits do |t|
      t.integer :api_key
      t.string :short_name
      t.string :name
      t.string :country
      t.text :svg_data
      t.text :track_coordinates_json

      t.timestamps
    end

    add_index :circuits, :api_key, unique: true
  end
end
