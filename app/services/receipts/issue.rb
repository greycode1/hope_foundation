module Receipts
  class Issue
    def self.call(donation:)
      new(donation:).call
    end

    def initialize(donation:)
      @donation = donation
    end

    def call
      return donation.receipt if donation.receipt.present?

      receipt = donation.create_receipt!(
        receipt_number: next_receipt_number,
        issued_at: Time.current
      )

      ReceiptMailer.with(receipt: receipt).donation_receipt.deliver_later
      receipt
    end

    private

    attr_reader :donation

    def next_receipt_number
      year = Time.current.year
      prefix = "#{year}-"
      last_number = Receipt.where("receipt_number LIKE ?", "#{prefix}%")
                           .order(receipt_number: :desc)
                           .limit(1)
                           .pick(:receipt_number)

      sequence = if last_number
        last_number.delete_prefix(prefix).to_i + 1
      else
        1
      end

      format("%s%05d", prefix, sequence)
    end
  end
end
