admin = User.find_or_initialize_by(email: "admin@hopefoundation.org")
admin.assign_attributes(
  name: "Admin User",
  password: "password123",
  password_confirmation: "password123",
  role: :admin
)
admin.save!

campaigns = [
  {
    title: "Clean Water for Rural Schools",
    slug: "clean-water-rural-schools",
    description: "Help us install water filtration systems in 12 rural schools. Every child deserves access to safe drinking water.",
    goal_cents: 50_000_00,
    status: :active
  },
  {
    title: "Winter Shelter Fund",
    slug: "winter-shelter-fund",
    description: "Provide warm meals, blankets, and emergency shelter for families facing homelessness this winter.",
    goal_cents: 25_000_00,
    status: :active
  },
  {
    title: "Scholarship Program 2026",
    slug: "scholarship-program-2026",
    description: "Fund scholarships for 50 students from underserved communities to pursue higher education.",
    goal_cents: 100_000_00,
    status: :active
  }
]

campaigns.each do |attrs|
  Campaign.find_or_create_by!(slug: attrs[:slug]) do |campaign|
    campaign.assign_attributes(attrs)
  end
end

puts "Seeded admin: admin@hopefoundation.org / password123"
puts "Seeded #{Campaign.count} campaigns"
