# Shared concern for handling money safely.
# We always convert dollars → cents to avoid float precision issues.

# In larger systems, you might use libraries like the `money` gem or external services for currency handling, formatting, and multi-currency support.
module MoneyConvertible
  extend ActiveSupport::Concern

  private

  def dollars_to_cents(amount)
    (amount.to_d * 100).round
  end

  def cents_to_dollars(cents)
    cents.to_d / 100
  end
end
