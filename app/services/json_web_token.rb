# frozen_string_literal: true

class JsonWebToken
  class << self
    def secret_key
      @secret_key ||= Rails.application.secret_key_base || ENV.fetch("SECRET_KEY_BASE", "test_secret_key_base_for_development_and_test_only")
    end

    def encode(payload, exp = 24.hours.from_now)
      payload[:exp] = exp.to_i
      JWT.encode(payload, secret_key)
    end

    def decode(token)
      decoded = JWT.decode(token, secret_key)[0]
      HashWithIndifferentAccess.new decoded
    rescue JWT::DecodeError => e
      nil
    end
  end
end
