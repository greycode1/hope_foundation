module Donations
  class CreateCheckoutSession
    def self.call(donation:)
      new(donation:).call
    end

    def initialize(donation:)
      @donation = donation
    end

    def call
      if mock_checkout?
        complete_mock_checkout!
        return success_url
      end

      session = Stripe::Checkout::Session.create(session_params)
      donation.update!(stripe_checkout_session_id: session.id)
      session.url
    end

    private

    attr_reader :donation

    def session_params
      base = {
        customer_email: donation.donor_email,
        line_items: [ line_item ],
        success_url: success_url,
        cancel_url: cancel_url,
        metadata: {
          donation_id: donation.id,
          campaign_id: donation.campaign_id
        }
      }

      if donation.recurring?
        base.merge(
          mode: "subscription",
          subscription_data: {
            metadata: {
              donation_id: donation.id,
              campaign_id: donation.campaign_id
            }
          }
        )
      else
        base.merge(mode: "payment")
      end
    end

    def line_item
      product_data = {
        name: "Donation to #{donation.campaign.title}",
        description: donation.dedication.presence
      }

      price_data = {
        currency: donation.currency,
        unit_amount: donation.amount_cents,
        product_data: product_data
      }

      if donation.recurring?
        price_data[:recurring] = { interval: "month" }
      end

      { price_data: price_data, quantity: 1 }
    end

    def success_url
      Rails.application.routes.url_helpers.success_donation_url(
        donation,
        host: default_host,
        protocol: default_protocol
      )
    end

    def cancel_url
      Rails.application.routes.url_helpers.campaign_url(
        donation.campaign,
        host: default_host,
        protocol: default_protocol
      )
    end

    def default_host
      ENV.fetch("APP_HOST", "localhost:3000")
    end

    def default_protocol
      ENV.fetch("APP_PROTOCOL", "http")
    end

    def mock_checkout?
      (Rails.env.development? || Rails.env.test?) && Stripe.api_key.blank?
    end

    def complete_mock_checkout!
      donation.update!(status: :succeeded, stripe_checkout_session_id: "mock_#{donation.id}")

      if donation.recurring?
        subscription = Subscription.create!(
          user: donation.user,
          campaign: donation.campaign,
          stripe_subscription_id: "mock_sub_#{donation.id}",
          stripe_customer_id: "mock_cus_#{donation.user_id || donation.id}",
          amount_cents: donation.amount_cents,
          currency: donation.currency,
          status: :active,
          interval: :month,
          donor_name: donation.donor_name,
          donor_email: donation.donor_email
        )
        donation.update!(subscription: subscription)
        donation.user&.update!(stripe_customer_id: subscription.stripe_customer_id)
      end

      Receipts::Issue.call(donation: donation)
    end
  end
end
