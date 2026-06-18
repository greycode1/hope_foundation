class MyDonationsController < ApplicationController
  before_action :authenticate_user!

  def index
    @donations = current_user.donations.recent.includes(:campaign, :receipt, :subscription)
    @subscriptions = Subscription.active_subscriptions
                                 .where(user: current_user)
                                 .or(Subscription.active_subscriptions.for_email(current_user.email))
                                 .includes(:campaign)
                                 .distinct
    authorize Donation
  end
end
