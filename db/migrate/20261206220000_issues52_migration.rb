# frozen_string_literal: true

class Issues52Migration < ActiveRecord::Migration[7.2]
  def change
    add_column :representatives, :bioguide_id, :string
    add_index :representatives, :bioguide_id
  end
end
