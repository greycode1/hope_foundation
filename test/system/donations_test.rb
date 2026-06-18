require "application_system_test_case"

class DonationsTest < ApplicationSystemTestCase
  setup do
    @campaign = campaigns(:active_campaign)
    ActionMailer::Base.deliveries.clear
  end

  test "guest makes a one-time donation" do
    visit campaign_path(@campaign)

    choose "One-time"
    fill_in "Amount (USD)", with: "50"
    fill_in "Full name", with: "Jane Donor"
    fill_in "Email", with: "jane@example.com"
    perform_enqueued_jobs do
      click_button "Donate securely"
    end

    assert_text "Thank you for your gift!"
    assert_text "$50.00"

    donation = Donation.order(:created_at).last
    assert donation.succeeded?
    assert donation.one_time?
    assert donation.receipt.present?
    assert_equal 1, ActionMailer::Base.deliveries.size
  end

  test "guest makes a monthly recurring donation" do
    visit campaign_path(@campaign)

    choose "Monthly"
    fill_in "Amount (USD)", with: "25"
    fill_in "Full name", with: "Monthly Donor"
    fill_in "Email", with: "monthly@example.com"
    click_button "Donate securely"

    assert_text "Thank you for your gift!"
    assert_text "$25.00"

    donation = Donation.order(:created_at).last
    assert donation.succeeded?
    assert donation.recurring?
    assert_not_nil donation.subscription
    assert donation.subscription.active?

    subscription = donation.subscription
    assert_equal @campaign, subscription.campaign
    assert_equal 2500, subscription.amount_cents
    assert_equal "monthly@example.com", subscription.donor_email
  end

  test "signed-in donor sees donation history and subscriptions" do
    sign_in_as(users(:donor))

    visit campaign_path(@campaign)
    choose "Monthly"
    fill_in "Amount (USD)", with: "30"
    fill_in "Full name", with: users(:donor).name
    fill_in "Email", with: users(:donor).email
    click_button "Donate securely"

    assert_text "Thank you for your gift!"

    visit my_donations_path

    assert_text "Monthly gifts"
    assert_text "$30.00 / month"
    assert_text "Manage billing"
    assert_text "Test Campaign"
  end

  test "donation form shows validation errors" do
    visit campaign_path(@campaign)

    click_button "Donate securely"

    assert_text "Amount cents is not a number"
  end
end
