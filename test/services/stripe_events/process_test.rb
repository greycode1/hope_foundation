require "test_helper"

class StripeEvents::ProcessTest < ActiveSupport::TestCase
  setup do
    @campaign = campaigns(:active_campaign)
    @donation = @campaign.donations.create!(
      donor_name: "Stripe Donor",
      donor_email: "stripe@example.com",
      amount_cents: 5000,
      status: :pending,
      donation_type: :recurring
    )
  end

  test "checkout.session.completed creates subscription for recurring donations" do
    session = Stripe::StripeObject.construct_from(
      id: "cs_test_123",
      mode: "subscription",
      customer: "cus_test_123",
      subscription: "sub_test_123",
      payment_intent: "pi_test_123",
      metadata: { "donation_id" => @donation.id.to_s, "campaign_id" => @campaign.id.to_s }
    )
    event = Stripe::Event.construct_from(type: "checkout.session.completed", data: { object: session })

    StripeEvents::Process.call(event: event)

    @donation.reload
    assert @donation.succeeded?
    assert_not_nil @donation.subscription
    assert_equal "sub_test_123", @donation.subscription.stripe_subscription_id
    assert_equal "cus_test_123", @donation.subscription.stripe_customer_id
    assert @donation.receipt.present?
  end

  test "invoice.paid creates renewal donation" do
    subscription = Subscription.create!(
      campaign: @campaign,
      stripe_subscription_id: "sub_test_456",
      stripe_customer_id: "cus_test_456",
      amount_cents: 5000,
      status: :active,
      interval: :month,
      donor_name: "Stripe Donor",
      donor_email: "stripe@example.com"
    )
    @donation.update!(status: :succeeded, subscription: subscription)

    invoice = Stripe::StripeObject.construct_from(
      id: "in_test_789",
      subscription: "sub_test_456",
      amount_paid: 5000,
      currency: "usd",
      payment_intent: "pi_test_789",
      billing_reason: "subscription_cycle"
    )
    event = Stripe::Event.construct_from(type: "invoice.paid", data: { object: invoice })

    assert_difference "Donation.count", 1 do
      StripeEvents::Process.call(event: event)
    end

    renewal = Donation.order(:created_at).last
    assert renewal.succeeded?
    assert_equal subscription, renewal.subscription
    assert_equal "in_test_789", renewal.stripe_invoice_id
    assert renewal.receipt.present?
  end

  test "customer.subscription.deleted cancels subscription" do
    subscription = Subscription.create!(
      campaign: @campaign,
      stripe_subscription_id: "sub_test_cancel",
      stripe_customer_id: "cus_test_cancel",
      amount_cents: 5000,
      status: :active,
      interval: :month,
      donor_name: "Stripe Donor",
      donor_email: "stripe@example.com"
    )

    stripe_sub = Stripe::StripeObject.construct_from(id: "sub_test_cancel", status: "canceled")
    event = Stripe::Event.construct_from(type: "customer.subscription.deleted", data: { object: stripe_sub })

    StripeEvents::Process.call(event: event)

    assert subscription.reload.canceled?
  end
end
