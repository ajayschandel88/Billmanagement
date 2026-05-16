class Product < ApplicationRecord
  UNIT_TYPES = %w[kg bunch quintal piece].freeze

  has_many :stock_entries, dependent: :destroy
  has_many :line_items,    dependent: :restrict_with_error
  has_many :wastages,      dependent: :restrict_with_error

  validates :name,      presence: true, uniqueness: { case_sensitive: false }
  validates :unit_type, inclusion: { in: UNIT_TYPES }
  validates :current_stock, numericality: { greater_than_or_equal_to: 0 }

  scope :active,    -> { where(active: true) }
  scope :by_name,   -> { order(:name) }
  scope :low_stock, -> { where("current_stock < ?", 10) }

  # Returns the cost price from the most recent stock entry.
  # This is snapshotted into line_items at billing time.
  def latest_cost_price
    stock_entries.order(purchased_on: :desc, created_at: :desc).first&.cost_price_per_unit || 0
  end

  # Add stock and update current_stock atomically
  def add_stock!(quantity, cost_price, user:, supplier: nil, notes: nil, date: Date.today)
    transaction do
      stock_entries.create!(
        quantity:             quantity,
        cost_price_per_unit:  cost_price,
        total_cost:           quantity * cost_price,
        user:                 user,
        supplier_name:        supplier,
        notes:                notes,
        purchased_on:         date
      )
      increment!(:current_stock, quantity)
    end
  end

  # Deduct stock (called when a sale is made)
  def deduct_stock!(quantity)
    raise ArgumentError, "Insufficient stock for #{name}" if current_stock < quantity
    decrement!(:current_stock, quantity)
  end

  # Log wastage and deduct from stock
  def record_wastage!(quantity, user:, reason: nil, date: Date.today)
    raise ArgumentError, "Insufficient stock to waste for #{name}" if current_stock < quantity
    cost = latest_cost_price
    transaction do
      wastages.create!(
        quantity:             quantity,
        cost_price_at_waste:  cost,
        total_loss:           quantity * cost,
        user:                 user,
        reason:               reason,
        wasted_on:            date
      )
      decrement!(:current_stock, quantity)
    end
  end

  def unit_label = unit_type
end