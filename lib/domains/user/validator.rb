# frozen_string_literal: true

require "dry-validation"

module Domains
  module User
    class Validator < Dry::Validation::Contract
      params do
        required(:name).filled(:string)
        required(:email).filled(:string)
        required(:password).filled(:string)
        required(:password_confirmation).filled(:string)
        optional(:age).maybe(:integer)
      end

      rule(:email) do
        unless URI::MailTo::EMAIL_REGEXP.match?(value)
          key.failure("must be a valid email address")
        end
      end

      rule(:password) do
        if key? && value.length < 6
          key.failure("must be at least 6 characters long")
        end
      end

      rule(:password, :password_confirmation) do
        if key? && values[:password] != values[:password_confirmation]
          key(:password_confirmation).failure("must match password")
        end
      end

      rule(:age) do
        if key? && value && (value < 0 || value > 150)
          key.failure("must be between 0 and 150")
        end
      end
    end
  end
end
