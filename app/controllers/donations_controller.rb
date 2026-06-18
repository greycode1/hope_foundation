class DonationsController < ApplicationController
  before_action :set_campaign, only: [ :new, :create ]
  before_action :set_donation, only: [ :show, :success ]

  def new
    @donation = @campaign.donations.build
    authorize @donation
  end

  def create
    @donation = @campaign.donations.build(donation_params)
    @donation.user = current_user if user_signed_in?
    @donation.status = :pending
    @donation.donation_type = donation_type_param
    authorize @donation

    if @donation.save
      checkout_url = Donations::CreateCheckoutSession.call(donation: @donation)
      redirect_to checkout_url, allow_other_host: true
    else
      render "campaigns/show", status: :unprocessable_entity
    end
  rescue Stripe::StripeError => e
    Rails.logger.error("Stripe error: #{e.message}")
    flash.now[:alert] = "Unable to start checkout. Please try again."
    render "campaigns/show", status: :unprocessable_entity
  end

  def success
    authorize @donation
  end

  def show
    authorize @donation
  end

  private

  def set_campaign
    @campaign = Campaign.friendly_find(params[:campaign_id])
  end

  def set_donation
    @donation = Donation.find(params[:id])
  end

  def donation_params
    permitted = params.require(:donation).permit(
      :amount_cents,
      :amount,
      :donor_name,
      :donor_email,
      :anonymous,
      :dedication,
      :donation_type
    )

    amount = permitted.delete(:amount)
    if amount.present?
      permitted[:amount_cents] = (amount.to_f * 100).round
    end

    permitted
  end

  def donation_type_param
    type = params.dig(:donation, :donation_type)
    type == "recurring" ? :recurring : :one_time
  end
end
