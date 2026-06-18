require "application_system_test_case"

class CampaignsTest < ApplicationSystemTestCase
  test "visiting the home page shows campaigns" do
    visit root_path

    assert_text "Give hope. Change lives."
    assert_text campaigns(:active_campaign).title
  end

  test "browsing campaigns" do
    visit campaigns_path

    assert_text "All campaigns"
    assert_text campaigns(:active_campaign).title
    assert_no_text campaigns(:draft_campaign).title
  end

  test "viewing a campaign shows donate form" do
    visit campaign_path(campaigns(:active_campaign))

    assert_text "Make a donation"
    assert_text "One-time"
    assert_text "Monthly"
    assert_button "Donate securely"
  end
end
