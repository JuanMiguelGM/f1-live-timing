# frozen_string_literal: true

class CreateSessions < ActiveRecord::Migration[8.1]
  def change
    create_table :sessions do |t|
      t.integer :api_session_key
      t.string :session_type
      t.string :status
      t.datetime :start_date
      t.datetime :end_date
      t.references :race, null: false, foreign_key: true

      t.timestamps
    end

    add_index :sessions, :api_session_key, unique: true
  end
end
