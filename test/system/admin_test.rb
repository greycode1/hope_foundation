require "application_system_test_case"

class AdminTest < ApplicationSystemTestCase
  test "admin can access dashboard" do
    sign_in_as(users(:admin))

    visit admin_root_path

    assert_text "Total raised"
    assert_text "Recent donations"
  end

  test "donor cannot access admin" do
    sign_in_as(users(:donor))

    visit admin_root_path

    assert_text "not authorized"
  end

  test "admin can create a campaign" do
    sign_in_as(users(:admin))

    visit new_admin_campaign_path

    fill_in "Title", with: "New School Fund"
    fill_in "Description", with: "Building classrooms for kids in need."
    fill_in "Goal amount (USD)", with: "75000"
    select "active", from: "Status"
    click_button "Create Campaign"

    assert_text "Campaign created."
    assert_text "New School Fund"
    assert Campaign.exists?(slug: "new-school-fund")
  end
end
