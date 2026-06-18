module DeviseHelper
  def devise_input_class
    "w-full border border-stone-300 rounded-lg px-3 py-2 focus:outline-none focus:ring-2 focus:ring-emerald-500 focus:border-emerald-500"
  end

  def devise_label_class
    "block text-sm font-medium text-stone-700 mb-1"
  end

  def devise_submit_class
    "w-full bg-emerald-600 text-white py-3 rounded-lg font-semibold hover:bg-emerald-700 cursor-pointer"
  end

  def devise_link_class
    "text-emerald-700 font-medium hover:underline"
  end
end
