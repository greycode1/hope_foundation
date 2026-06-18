module Subscriptions
  class CreatePortalSession
    def self.call(user:)
      new(user:).call
    end

    def initialize(user:)
      @user = user
    end

    def call
      if mock_portal?
        return mock_portal_url
      end

      customer_id = resolve_customer_id
      raise Stripe::InvalidRequestError.new("No billing account found", "customer") if customer_id.blank?

      Stripe::BillingPortal::Session.create(
        customer: customer_id,
        return_url: return_url
      ).url
    end

    private

    attr_reader :user

    def resolve_customer_id
      return user.stripe_customer_id if user.stripe_customer_id.present?

      Subscription.active_subscriptions.for_email(user.email).pick(:stripe_customer_id)
    end

    def return_url
      Rails.application.routes.url_helpers.my_donations_url(
        host: ENV.fetch("APP_HOST", "localhost:3000"),
        protocol: ENV.fetch("APP_PROTOCOL", "http")
      )
    end

    def mock_portal?
      (Rails.env.development? || Rails.env.test?) && Stripe.api_key.blank?
    end

    def mock_portal_url
      Rails.application.routes.url_helpers.my_donations_url(
        host: ENV.fetch("APP_HOST", "localhost:3000"),
        protocol: ENV.fetch("APP_PROTOCOL", "http")
      )
    end
  end
end
