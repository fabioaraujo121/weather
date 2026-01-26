class CreateForecasts < ActiveRecord::Migration[8.1]
  def change
    create_table :forecasts do |t|
      t.string :zip_code, null: false
      t.decimal :current_temp, precision: 5, scale: 2
      t.decimal :feels_like, precision: 5, scale: 2
      t.decimal :high_temp, precision: 5, scale: 2
      t.decimal :low_temp, precision: 5, scale: 2
      t.integer :humidity
      t.string :description
      t.string :icon_code
      t.jsonb :extended_forecast, default: []
      t.string :provider
      t.datetime :fetched_at
      t.datetime :expires_at
      t.timestamps
    end

    add_index :forecasts, :zip_code
    add_index :forecasts, [ :zip_code, :expires_at ]
  end
end
