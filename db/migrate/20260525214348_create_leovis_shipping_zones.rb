class CreateLeovisShippingZones < ActiveRecord::Migration[7.2]
  def change
    create_table :leovis_shipping_zones do |t|
      t.string :state_code
      t.decimal :weight_min_kg
      t.decimal :weight_max_kg
      t.decimal :base_cost
      t.string :carrier_name
      t.decimal :free_threshold

      t.timestamps
    end
  end
end
