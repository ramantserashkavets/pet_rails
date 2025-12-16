# frozen_string_literal: true

module Domains
  module User
    class Base
      ERROR_USER_SAVE_FAILED = "auth.user_save_failed"
      SANITIZED_FIELDS = [ :id, :name, :email, :age, :active, :password_digest ].freeze

      def find(id)
        user = ::User.find_by(id: id)
        return nil unless user

        user.slice(*SANITIZED_FIELDS)
      end

      def find_by_email(email)
        user = ::User.find_by(email: email)
        return nil unless user

        user.slice(*SANITIZED_FIELDS)
      end

      def create(params)
        result = Validator.new.call(params)

        unless result.success?
          return { success: false, errors: result.errors.to_h }
        end

        user = ::User.new(params)

        if user.save
          { success: true, user: user }
        else
          { success: false, error: I18n.t(ERROR_USER_SAVE_FAILED) }
        end
      end
    end
  end
end
