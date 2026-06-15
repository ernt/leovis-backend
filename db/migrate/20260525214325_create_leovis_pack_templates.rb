class CreateLeovisPackTemplates < ActiveRecord::Migration[7.2]
  def change
    create_table :leovis_pack_templates do |t|
      t.references :spree_product, null: false, foreign_key: true
      t.jsonb :sizes
      t.integer :min_corridas

      t.timestamps
    end
  end
end
