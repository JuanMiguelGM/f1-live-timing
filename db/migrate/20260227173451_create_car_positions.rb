# frozen_string_literal: true

class CreateCarPositions < ActiveRecord::Migration[8.1]
  def change
    create_table :car_positions do |t|
      t.references :session, null: false, foreign_key: true
      t.references :driver, null: false, foreign_key: true
      t.float :x
      t.float :y
      t.float :z
      t.datetime :recorded_at

      t.timestamps
    end

    add_index :car_positions, %i[session_id driver_id], unique: true
  end
end
