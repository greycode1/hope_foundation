class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  enum :role, { donor: 0, admin: 1 }

  has_many :donations, dependent: :nullify
  has_many :subscriptions, dependent: :nullify

  validates :name, presence: true, on: :update

  def admin?
    role == "admin"
  end
end
