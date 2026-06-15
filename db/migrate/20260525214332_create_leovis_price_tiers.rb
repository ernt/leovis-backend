class CreateLeovisPriceTiers < ActiveRecord::Migration[7.2]
  def change
    create_table :leovis_price_tiers do |t|
      t.string :name
      t.integer :min_qty
      t.integer :max_qty
      t.decimal :discount_percent
      t.boolean :active

      t.timestamps
    end
  end
end
