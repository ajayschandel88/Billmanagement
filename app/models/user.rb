class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  ROLES = %w[owner staff].freeze

  has_many :invoices,     dependent: :restrict_with_error
  has_many :stock_entries, dependent: :restrict_with_error
  has_many :wastages,     dependent: :restrict_with_error

  validates :full_name, presence: true
  validates :role,       inclusion: { in: ROLES }

  def owner? = role == "owner"
  def staff? = role == "staff"
end