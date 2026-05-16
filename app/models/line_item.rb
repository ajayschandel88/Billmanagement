class LineItem < ApplicationRecord
  belongs_to :invoice
  belongs_to :product

  validates :quantity,                numericality: { greater_than: 0 }
  validates :selling_price_per_unit,  numericality: { greater_than: 0 }
  validates :cost_price_at_sale,      numericality: { greater_than_or_equal_to: 0 }

  before_validation :snapshot_cost_price
  before_validation :compute_subtotal_and_profit

  private

  # At billing time, snapshot the current cost price of the product.
  # This ensures P&L stays accurate even if purchase prices change later.
  def snapshot_cost_price
    return if cost_price_at_sale.present? && cost_price_at_sale.to_d > 0
    self.cost_price_at_sale = product&.latest_cost_price || 0
  end

  def compute_subtotal_and_profit
    return unless quantity && selling_price_per_unit && cost_price_at_sale
    self.subtotal        = quantity * selling_price_per_unit
    self.profit_on_item  = quantity * (selling_price_per_unit - cost_price_at_sale)
  end
end