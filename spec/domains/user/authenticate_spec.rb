# frozen_string_literal: true

require "rails_helper"

RSpec.describe Domains::User::Authenticate do
  subject(:domain) { described_class.new }

  let(:user_params) do
    {
      name: "Test User",
      email: "test@example.com",
      password: "password123",
      password_confirmation: "password123",
      age: 25
    }
  end

  let!(:user) { User.create!(user_params) }
  let(:valid_token) { JsonWebToken.encode(user_id: user.id) }

  describe "#by_credentials" do
    context "with valid credentials" do
      it "returns success with user data" do
        result = domain.by_credentials(user.email, "password123")
        expect(result[:success]).to be true
        expect(result[:user].id).to eq(user.id)
      end
    end

    context "with invalid email" do
      it "returns error" do
        result = domain.by_credentials("wrong@example.com", "password123")
        expect(result[:success]).to be false
        expect(result[:error]).to eq(I18n.t("auth.invalid_credentials"))
      end
    end

    context "with invalid password" do
      it "returns error" do
        result = domain.by_credentials(user.email, "wrongpassword")
        expect(result[:success]).to be false
        expect(result[:error]).to eq(I18n.t("auth.invalid_credentials"))
      end
    end

    context "with nil email" do
      it "returns error" do
        result = domain.by_credentials(nil, "password123")
        expect(result[:success]).to be false
        expect(result[:error]).to eq(I18n.t("auth.invalid_credentials"))
      end
    end

    context "with nil password" do
      it "returns error" do
        result = domain.by_credentials(user.email, nil)
        expect(result[:success]).to be false
        expect(result[:error]).to eq(I18n.t("auth.invalid_credentials"))
      end
    end
  end

  describe "#by_token" do
    context "with valid token" do
      it "returns success with user data" do
        result = domain.by_token(valid_token)
        expect(result[:success]).to be true
        expect(result[:user].id).to eq(user.id)
      end
    end

    context "with invalid token" do
      it "returns error" do
        result = domain.by_token("invalid.token.here")
        expect(result[:success]).to be false
        expect(result[:error]).to eq(I18n.t("auth.invalid_token"))
      end
    end

    context "with expired token" do
      let(:expired_token) { JsonWebToken.encode({ user_id: user.id }, 1.second.ago) }

      it "returns error" do
        sleep(1)
        result = domain.by_token(expired_token)
        expect(result[:success]).to be false
        expect(result[:error]).to eq(I18n.t("auth.invalid_token"))
      end
    end

    context "with nil token" do
      it "returns error" do
        result = domain.by_token(nil)
        expect(result[:success]).to be false
        expect(result[:error]).to eq(I18n.t("auth.no_token"))
      end
    end

    context "with token for non-existent user" do
      let(:invalid_user_token) { JsonWebToken.encode(user_id: 99999) }

      it "returns error" do
        result = domain.by_token(invalid_user_token)
        expect(result[:success]).to be false
        expect(result[:error]).to eq(I18n.t("auth.user_not_found"))
      end
    end
  end
end
