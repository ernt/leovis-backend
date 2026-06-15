class CreateLeovisCfdiRecords < ActiveRecord::Migration[7.2]
  def change
    create_table :leovis_cfdi_records do |t|
      t.references :spree_order, null: false, foreign_key: true
      t.string :rfc
      t.string :uuid
      t.string :xml_url
      t.string :pdf_url
      t.integer :status
      t.datetime :emitted_at

      t.timestamps
    end
    add_index :leovis_cfdi_records, :uuid, unique: true
  end
end
