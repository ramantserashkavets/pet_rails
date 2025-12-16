# frozen_string_literal: true

require "rails_helper"

RSpec.describe JsonWebToken do
  let(:payload) { { user_id: 1 } }

  describe ".encode" do
    it "returns a valid JWT token" do
      token = JsonWebToken.encode(payload)
      expect(token).to be_a(String)
      expect(token.split(".").length).to eq(3)
    end

    it "includes custom expiration time" do
      exp = 1.hour.from_now
      token = JsonWebToken.encode(payload, exp)
      decoded = JsonWebToken.decode(token)
      expect(decoded[:exp]).to be_within(1).of(exp.to_i)
    end

    it "includes default expiration time of 24 hours" do
      token = JsonWebToken.encode(payload)
      decoded = JsonWebToken.decode(token)
      expect(decoded[:exp]).to be_within(60).of(24.hours.from_now.to_i)
    end
  end

  describe ".decode" do
    it "decodes a valid token" do
      token = JsonWebToken.encode(payload)
      decoded = JsonWebToken.decode(token)
      expect(decoded[:user_id]).to eq(payload[:user_id])
    end

    it "returns nil for invalid token" do
      invalid_token = "invalid.token.here"
      expect(JsonWebToken.decode(invalid_token)).to be_nil
    end

    it "returns nil for expired token" do
      exp = 1.second.ago
      token = JsonWebToken.encode(payload, exp)
      sleep(1)
      expect(JsonWebToken.decode(token)).to be_nil
    end

    it "returns nil for nil token" do
      expect(JsonWebToken.decode(nil)).to be_nil
    end
  end
end
