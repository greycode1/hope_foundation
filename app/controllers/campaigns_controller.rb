class CampaignsController < ApplicationController
  def index
    @campaigns = policy_scope(Campaign).order(created_at: :desc)
  end

  def show
    @campaign = Campaign.friendly_find(params[:id])
    authorize @campaign
    @donation = Donation.new
  end
end
