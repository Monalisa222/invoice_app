# Payment represents a transaction applied to an invoice.
# Amount is stored in cents and linked to a payment method.
require_relative 'money_convertible'

class Payment < ActiveRecord::Base
  include MoneyConvertible

  # Each payment belongs to one invoice
  belongs_to :invoice

  # Our DB column is payment_method_id
  # Rails enum expects payment_method
  # This maps them together cleanly without changing DB
  alias_attribute :payment_method, :payment_method_id

  # Enum replaces manual hash mapping from old code
  # Cleaner, safer, and gives helper methods
  enum payment_method: {
    cash: 0,
    check: 1,
    charge: 2
  }

  # Validations
  validates :amount, presence: true,
                     numericality: { greater_than: 0 }
  validates :payment_method, presence: true

  # Business rule validation (extra safety, not concurrency-safe)
  validate :amount_cannot_exceed_invoice

  # Helper for UI
  def amount_dollars
    cents_to_dollars(amount)
  end

  private

  # Prevents paying more than remaining balance
  # This is NOT safe for race conditions (handled in Invoice)
  def amount_cannot_exceed_invoice
    return unless invoice && amount

    if amount > invoice.amount_owed
      errors.add(:amount, "exceeds remaining invoice balance")
    end
  end
end
