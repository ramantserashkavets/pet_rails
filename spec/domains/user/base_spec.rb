# frozen_string_literal: true

require "rails_helper"

RSpec.describe Domains::User::Base do
  subject(:domain) { described_class.new }

  let(:valid_params) do
    {
      name: "John Doe",
      email: "john@example.com",
      password: "password123",
      password_confirmation: "password123",
      age: 30,
      active: true
    }
  end

  let(:invalid_params) do
    {
      name: "",
      email: "invalid",
      password: "123",
      age: 200
    }
  end

  describe "#create" do
    context "with valid parameters" do
      it "creates a new user" do
        expect {
          domain.create(valid_params)
        }.to change(User, :count).by(1)
      end

      it "returns success result with user data" do
        result = domain.create(valid_params)
        expect(result[:success]).to be true
        expect(result[:user]).to be_a(User)
        expect(result[:user].email).to eq("john@example.com")
      end
    end

    context "with invalid parameters" do
      it "does not create a user" do
        expect {
          domain.create(invalid_params)
        }.not_to change(User, :count)
      end

      it "returns validation errors" do
        result = domain.create(invalid_params)
        expect(result[:success]).to be false
        expect(result[:errors]).to be_present
      end
    end

    context "with duplicate email" do
      before { User.create!(valid_params) }

      it "returns error key" do
        result = domain.create(valid_params)
        expect(result[:success]).to be false
        expect(result[:error]).to eq(I18n.t("auth.user_save_failed"))
      end
    end
  end

  describe "#find_by_email" do
    let!(:user) { User.create!(valid_params) }

    context "when user exists" do
      it "returns hash with selected attributes" do
        result = domain.find_by_email(user.email)
        expect(result).to be_a(Hash)
        expect(result["email"]).to eq(user.email)
      end

      it "includes password_digest" do
        result = domain.find_by_email(user.email)
        expect(result["password_digest"]).to be_present
      end
    end

    context "when user does not exist" do
      it "returns nil" do
        result = domain.find_by_email("nonexistent@example.com")
        expect(result).to be_nil
      end
    end
  end

  describe "#find" do
    let!(:user) { User.create!(valid_params) }

    context "when user exists" do
      it "returns hash with selected attributes" do
        result = domain.find(user.id)
        expect(result).to be_a(Hash)
        expect(result["id"]).to eq(user.id)
      end
    end

    context "when user does not exist" do
      it "returns nil" do
        result = domain.find(99999)
        expect(result).to be_nil
      end
    end
  end
end
