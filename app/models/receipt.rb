class Receipt < ApplicationRecord
  belongs_to :donation

  validates :receipt_number, presence: true, uniqueness: true
  validates :issued_at, presence: true
end
