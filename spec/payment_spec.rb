require 'spec_helper'

RSpec.describe Payment do
  it "converts amount to cents" do
    invoice = Invoice.create(invoice_total: 100.00)
    payment = invoice.payments.create(amount: 1050, payment_method: :cash)

    expect(payment.amount).to eq(1050)
  end

  it "rejects invalid payment" do
    payment = Payment.new
    expect(payment.valid?).to be false
  end

  it "is invalid without amount" do
    payment = Payment.new
    expect(payment.valid?).to be false
  end

  it "is invalid with negative amount" do
    invoice = Invoice.create(invoice_total: 100.00)
    payment = invoice.payments.build(amount: -10, payment_method: :cash)

    expect(payment.valid?).to be false
  end
end
