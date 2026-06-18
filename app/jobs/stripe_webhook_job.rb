class StripeWebhookJob < ApplicationJob
  queue_as :default

  def perform(event_json)
    event = Stripe::Event.construct_from(JSON.parse(event_json))
    StripeEvents::Process.call(event: event)
  end
end
