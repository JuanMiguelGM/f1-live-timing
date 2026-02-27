class CreateTeamRadios < ActiveRecord::Migration[8.1]
  def change
    create_table :team_radios do |t|
      t.references :session, null: false, foreign_key: true
      t.references :driver, null: false, foreign_key: true
      t.string :recording_url
      t.datetime :recorded_at

      t.timestamps
    end

    add_index :team_radios, %i[session_id recorded_at]
  end
end
