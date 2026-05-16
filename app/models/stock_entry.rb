class StockEntry < ApplicationRecord
  belongs_to :product
  belongs_to :user

  validates :quantity,            numericality: { greater_than: 0 }
  validates :cost_price_per_unit, numericality: { greater_than: 0 }
  validates :purchased_on,        presence: true

  before_validation :compute_total_cost

  scope :for_date,  ->(date) { where(purchased_on: date) }
  scope :this_month, -> { where(purchased_on: Date.current.beginning_of_month..Date.current.end_of_month) }
  scope :this_year,  -> { where(purchased_on: Date.current.beginning_of_year..Date.current.end_of_year) }

  private

  def compute_total_cost
    return unless quantity && cost_price_per_unit
    self.total_cost = quantity * cost_price_per_unit
  end
end