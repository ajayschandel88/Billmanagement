class Invoice < ApplicationRecord
  belongs_to :user
  has_many   :line_items, dependent: :destroy
  accepts_nested_attributes_for :line_items,
    reject_if: ->(attrs) { attrs[:product_id].blank? || attrs[:quantity].blank? },
    allow_destroy: true

  PAYMENT_TYPES = %w[cash credit].freeze
  STATUSES      = %w[paid pending cancelled].freeze

  validates :invoice_number, presence: true, uniqueness: true
  validates :payment_type,   inclusion: { in: PAYMENT_TYPES }
  validates :status,         inclusion: { in: STATUSES }
  validates :subtotal, :total_amount, numericality: { greater_than_or_equal_to: 0 }

  before_validation :generate_invoice_number, on: :create
  before_validation :compute_totals
  after_create      :deduct_stock!

  scope :for_date,   ->(date) { where(created_at: date.beginning_of_day..date.end_of_day) }
  scope :this_month, -> { where(created_at: Date.current.beginning_of_month..Date.current.end_of_month) }
  scope :this_year,  -> { where(created_at: Date.current.beginning_of_year..Date.current.end_of_year) }
  scope :paid,       -> { where(status: "paid") }
  scope :credit,     -> { where(payment_type: "credit") }

  # Total revenue across a collection
  def self.total_revenue   = sum(:total_amount)
  def self.total_profit    = joins(:line_items).sum("line_items.profit_on_item")
  def self.total_cost      = joins(:line_items).sum("line_items.cost_price_at_sale * line_items.quantity")

  def total_profit
    line_items.sum(:profit_on_item)
  end

  def paid?      = status == "paid"
  def pending?   = status == "pending"
  def cash?      = payment_type == "cash"
  def credit?    = payment_type == "credit"

  private

  def generate_invoice_number
    return if invoice_number.present?
    prefix = "VB"
    date   = Date.today.strftime("%Y%m%d")
    seq    = (Invoice.where("DATE(created_at) = ?", Date.today).count || 0 ) + 1
    self.invoice_number = "#{prefix}-#{date}-#{seq.to_s.rjust(4, '0')}"
  end

  def compute_totals
    # binding.pry
    self.subtotal     = line_items.reject(&:marked_for_destruction?).sum(&:subtotal).to_d
    self.total_amount = subtotal - discount.to_d
    self.balance_due  = total_amount - amount_paid.to_d

    # self.subtotal     = 10
    # self.total_amount = 20
    # self.balance_due  = 30

  end

  def deduct_stock!
    line_items.each do |item|
      item.product.deduct_stock!(item.quantity)
    end
  end
end