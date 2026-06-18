class BillingPortalController < ApplicationController
  before_action :authenticate_user!

  def create
    portal_url = Subscriptions::CreatePortalSession.call(user: current_user)
    redirect_to portal_url, allow_other_host: true
  rescue Stripe::StripeError
    redirect_to my_donations_path, alert: "Unable to open billing portal. You may not have an active recurring gift."
  end
end
