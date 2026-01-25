class CreateWeatherSearches < ActiveRecord::Migration[8.1]
  def change
    create_table :weather_searches do |t|
      t.string :original_address, null: false
      t.string :zip_code, null: false
      t.string :city
      t.string :state
      t.string :country, default: 'US'
      t.string :provider_used
      t.boolean :from_cache, default: false
      t.timestamps
    end

    add_index :weather_searches, :zip_code
    add_index :weather_searches, :created_at
  end
end
