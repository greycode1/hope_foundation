module StripeEvents
  class Process
    HANDLED_EVENTS = %w[
      checkout.session.completed
      checkout.session.expired
      invoice.paid
      invoice.payment_failed
      customer.subscription.deleted
      customer.subscription.updated
    ].freeze

    def self.call(event:)
      new(event:).call
    end

    def initialize(event:)
      @event = event
    end

    def call
      return unless HANDLED_EVENTS.include?(event.type)

      send(:"handle_#{event.type.tr('.', '_')}")
    end

    private

    attr_reader :event

    def handle_checkout_session_completed
      session = event.data.object
      donation = Donation.find_by(id: session.metadata["donation_id"])
      return unless donation
      return if donation.succeeded?

      if session.mode == "subscription"
        complete_recurring_checkout!(donation, session)
      else
        donation.update!(
          status: :succeeded,
          stripe_payment_intent_id: session.payment_intent
        )
        Receipts::Issue.call(donation: donation)
      end
    end

    def handle_checkout_session_expired
      session = event.data.object
      donation = Donation.find_by(id: session.metadata["donation_id"])
      return unless donation
      return unless donation.pending?

      donation.update!(status: :failed)
    end

    def handle_invoice_paid
      invoice = event.data.object
      return if invoice.subscription.blank?
      return if Donation.exists?(stripe_invoice_id: invoice.id)

      subscription = Subscription.find_by(stripe_subscription_id: invoice.subscription)
      return unless subscription

      if invoice.billing_reason == "subscription_create"
        initial = subscription.donations.succeeded.order(:created_at).first
        if initial && initial.stripe_invoice_id.blank?
          initial.update!(stripe_invoice_id: invoice.id)
          return
        end
      end

      donation = subscription.campaign.donations.create!(
        user: subscription.user,
        subscription: subscription,
        amount_cents: invoice.amount_paid,
        currency: invoice.currency,
        status: :succeeded,
        donation_type: :recurring,
        donor_name: subscription.donor_name,
        donor_email: subscription.donor_email,
        stripe_invoice_id: invoice.id,
        stripe_payment_intent_id: invoice.payment_intent
      )

      Receipts::Issue.call(donation: donation)
    end

    def handle_invoice_payment_failed
      invoice = event.data.object
      return if invoice.subscription.blank?

      subscription = Subscription.find_by(stripe_subscription_id: invoice.subscription)
      subscription&.update!(status: :past_due)
    end

    def handle_customer_subscription_deleted
      stripe_subscription = event.data.object
      subscription = Subscription.find_by(stripe_subscription_id: stripe_subscription.id)
      subscription&.update!(status: :canceled)
    end

    def handle_customer_subscription_updated
      stripe_subscription = event.data.object
      subscription = Subscription.find_by(stripe_subscription_id: stripe_subscription.id)
      return unless subscription

      status = case stripe_subscription.status
      when "active", "trialing" then :active
      when "past_due", "unpaid" then :past_due
      when "canceled", "incomplete_expired" then :canceled
      else subscription.status
      end

      subscription.update!(status: status)
    end

    def complete_recurring_checkout!(donation, session)
      user = donation.user || User.find_by(email: donation.donor_email)
      customer_id = session.customer

      user&.update!(stripe_customer_id: customer_id)

      subscription = Subscription.create!(
        user: user,
        campaign: donation.campaign,
        stripe_subscription_id: session.subscription,
        stripe_customer_id: customer_id,
        amount_cents: donation.amount_cents,
        currency: donation.currency,
        status: :active,
        interval: :month,
        donor_name: donation.donor_name,
        donor_email: donation.donor_email
      )

      donation.update!(
        status: :succeeded,
        subscription: subscription,
        stripe_payment_intent_id: session.payment_intent
      )

      Receipts::Issue.call(donation: donation)
    end
  end
end
