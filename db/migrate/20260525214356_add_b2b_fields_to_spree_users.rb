class AddB2bFieldsToSpreeUsers < ActiveRecord::Migration[7.2]
  def change
    add_column :spree_users, :rfc, :string
    add_column :spree_users, :fiscal_regime, :string
    add_column :spree_users, :postal_code, :string
    add_column :spree_users, :is_validated, :boolean
    add_column :spree_users, :validated_at, :datetime
add_reference :spree_users, :price_tier, null: true, foreign_key: { to_table: :leovis_price_tiers }  
end
end