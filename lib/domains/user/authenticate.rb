# frozen_string_literal: true

module Domains
  module User
    class Authenticate
      ERROR_NO_TOKEN = "auth.no_token"
      ERROR_INVALID_TOKEN = "auth.invalid_token"
      ERROR_USER_NOT_FOUND = "auth.user_not_found"
      ERROR_INVALID_CREDENTIALS = "auth.invalid_credentials"

      def by_credentials(email, password)
        user = ::User.find_by(email: email)

        if user&.authenticate(password)
          { success: true, user: user }
        else
          { success: false, error: I18n.t(ERROR_INVALID_CREDENTIALS) }
        end
      end

      def by_token(token)
        return { success: false, error: I18n.t(ERROR_NO_TOKEN) } if token.blank?

        decoded = JsonWebToken.decode(token)
        return { success: false, error: I18n.t(ERROR_INVALID_TOKEN) } unless decoded

        user = ::User.find_by(id: decoded[:user_id])
        return { success: false, error: I18n.t(ERROR_USER_NOT_FOUND) } unless user

        { success: true, user: user }
      rescue ActiveRecord::RecordNotFound
        { success: false, error: I18n.t(ERROR_USER_NOT_FOUND) }
      rescue => e
        { success: false, error: I18n.t(ERROR_INVALID_TOKEN) }
      end
    end
  end
end
