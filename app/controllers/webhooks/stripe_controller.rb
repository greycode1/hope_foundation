module Webhooks
  class StripeController < ApplicationController
    skip_before_action :verify_authenticity_token

    def create
      payload = request.body.read
      signature = request.env["HTTP_STRIPE_SIGNATURE"]

      event = Stripe::Webhook.construct_event(
        payload,
        signature,
        webhook_secret
      )

      StripeWebhookJob.perform_later(event.to_json)
      head :ok
    rescue JSON::ParserError, Stripe::SignatureVerificationError
      head :bad_request
    end

    private

    def webhook_secret
      ENV.fetch("STRIPE_WEBHOOK_SECRET")
    end
  end
end
