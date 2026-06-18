module Admin
  class DonationsController < BaseController
    def index
      @donations = Donation.recent.includes(:campaign, :user, :receipt)
      @donations = @donations.where(status: params[:status]) if params[:status].present?
      @donations = @donations.where(campaign_id: params[:campaign_id]) if params[:campaign_id].present?
    end

    def show
      @donation = Donation.find(params[:id])
    end
  end
end
