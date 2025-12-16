class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  before_action :set_locale

  private

  def set_locale
    I18n.locale = extract_locale || I18n.default_locale
  end

  def extract_locale
    locale = request.headers["Accept-Language"]&.scan(/^[a-z]{2}/)&.first
    I18n.available_locales.map(&:to_s).include?(locale) ? locale : nil
  end
end
