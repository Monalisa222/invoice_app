require 'spec_helper'

RSpec.describe Invoice do
  it "converts dollars to cents" do
    invoice = Invoice.create(invoice_total: 200.00)
    expect(invoice.invoice_total).to eq(20000)
  end

  it "handles payments correctly" do
    invoice = Invoice.create(invoice_total: 200.00)
    invoice.record_payment(50.00, :cash)

    expect(invoice.amount_owed).to eq(15000)
  end

  it "prevents overpayment" do
    invoice = Invoice.create(invoice_total: 100.00)

    expect {
      invoice.record_payment(200.00, :cash)
    }.to raise_error
  end

  it "rejects invalid payment amount" do
    invoice = Invoice.create(invoice_total: 100.00)

    expect {
      invoice.record_payment(nil, :cash)
    }.to raise_error(ArgumentError)

    expect {
      invoice.record_payment(0, :cash)
    }.to raise_error(ArgumentError)
  end
end
