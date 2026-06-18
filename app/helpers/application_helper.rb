module ApplicationHelper
  def format_money(cents, currency: "usd")
    unit = currency.to_s.downcase == "usd" ? "$" : "#{currency.to_s.upcase} "
    number_to_currency(cents / 100.0, unit: unit)
  end

  def org_name
    ENV.fetch("ORG_LEGAL_NAME", "Hope Foundation")
  end
end
