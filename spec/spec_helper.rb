require 'active_record'
require 'rspec'
require 'active_support/all'

# DB connection
ActiveRecord::Base.establish_connection(
  adapter: 'sqlite3',
  database: ':memory:'
)

# Schema
ActiveRecord::Schema.define do
  create_table :invoices do |t|
    t.integer :invoice_total
    t.timestamps
  end

  create_table :payments do |t|
    t.integer :invoice_id
    t.integer :payment_method_id
    t.integer :amount
    t.timestamps
  end
end

# Load models
require_relative '../invoice'
require_relative '../payment'
