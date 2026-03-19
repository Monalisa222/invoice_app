# Invoice represents a bill with a total amount (stored in cents).
# Payments are recorded against it.
require_relative 'money_convertible'

class Invoice < ActiveRecord::Base
  include MoneyConvertible

  # Associations
  has_many :payments, dependent: :destroy

  # Validations ensure data integrity at DB level
  validates :invoice_total, presence: true,
                            numericality: { greater_than_or_equal_to: 0 }

  # We normalize BEFORE validation so all logic always works with cents
  before_validation :normalize_invoice_total_to_cents

  # Returns true if invoice is fully paid or overpaid
  # Using <= 0 prevents edge case bugs if overpayment happens
  def fully_paid?
    amount_owed <= 0
  end

  # Remaining balance in cents
  def amount_owed
    invoice_total - payments.sum(:amount)
  end

  # Helper for UI (returns dollars)
  def amount_owed_dollars
    cents_to_dollars(amount_owed)
  end

  # Safely records a payment
  # Handles:
  # - invalid input
  # - overpayment
  # - race conditions
  def record_payment(amount_dollars, payment_method)
    raise ArgumentError, "Invalid amount" if amount_dollars.nil? || amount_dollars <= 0

    amount_cents = dollars_to_cents(amount_dollars)

    # Lock prevents two concurrent payments from corrupting balance
    with_lock do
      if amount_cents > amount_owed
        raise StandardError, "Payment exceeds remaining balance"
      end

      payments.create!(
        amount: amount_cents,
        payment_method: payment_method
      )
    end
  end

  private

  # Converts input dollars → cents before validation
  # This allows API/UI to send 200.00 instead of 20000
  def normalize_invoice_total_to_cents
    return if invoice_total.nil?

    self.invoice_total = dollars_to_cents(invoice_total)
  end
end
