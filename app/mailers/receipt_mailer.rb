class ReceiptMailer < ApplicationMailer
  def donation_receipt
    @receipt = params[:receipt]
    @donation = @receipt.donation
    @campaign = @donation.campaign

    mail(
      to: @donation.donor_email,
      subject: "Thank you for your donation — Receipt #{@receipt.receipt_number}"
    )
  end
end
