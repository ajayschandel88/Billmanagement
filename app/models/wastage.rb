class Wastage < ApplicationRecord
  belongs_to :product
  belongs_to :user

  validates :quantity,            numericality: { greater_than: 0 }
  validates :cost_price_at_waste, numericality: { greater_than_or_equal_to: 0 }
  validates :wasted_on,           presence: true

  before_validation :compute_total_loss

  scope :for_date,   ->(date) { where(wasted_on: date) }
  scope :this_month, -> { where(wasted_on: Date.current.beginning_of_month..Date.current.end_of_month) }
  scope :this_year,  -> { where(wasted_on: Date.current.beginning_of_year..Date.current.end_of_year) }

  def self.total_loss = sum(:total_loss)

  private

  def compute_total_loss
    return unless quantity && cost_price_at_waste
    self.total_loss = quantity * cost_price_at_waste
  end
end