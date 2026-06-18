class PagesController < ApplicationController
  def home
    @campaigns = Campaign.featured.limit(6)
    @total_raised = Donation.succeeded.sum(:amount_cents)
    @donor_count = Donation.succeeded.distinct.count(:donor_email)
  end

  def about
  end

  def privacy
  end
end
