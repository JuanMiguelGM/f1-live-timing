class CreateRaceControlMessages < ActiveRecord::Migration[8.1]
  def change
    create_table :race_control_messages do |t|
      t.references :session, null: false, foreign_key: true
      t.string :category
      t.string :flag
      t.string :scope
      t.integer :sector
      t.text :message
      t.integer :driver_number
      t.integer :lap_number
      t.datetime :recorded_at

      t.timestamps
    end

    add_index :race_control_messages, %i[session_id recorded_at]
  end
end
