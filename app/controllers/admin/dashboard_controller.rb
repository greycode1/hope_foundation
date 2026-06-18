module Admin
  class DashboardController < BaseController
    def show
      @total_raised = Donation.succeeded.sum(:amount_cents)
      @donation_count = Donation.succeeded.count
      @active_campaigns = Campaign.active.count
      @recent_donations = Donation.recent.includes(:campaign).limit(10)
    end
  end
end
