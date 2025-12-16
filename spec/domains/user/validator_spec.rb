# frozen_string_literal: true

require "rails_helper"

RSpec.describe Domains::User::Validator do
  subject(:validator) { described_class.new }

  describe "#call" do
    context "with valid parameters" do
      let(:valid_params) do
        {
          name: "John Doe",
          email: "john@example.com",
          password: "password123",
          password_confirmation: "password123",
          age: 25,
          active: true
        }
      end

      it "returns success" do
        result = validator.call(valid_params)
        expect(result.success?).to be true
      end
    end

    context "with invalid email" do
      let(:params) { { name: "John", email: "invalid-email", password: "password123", age: 25 } }

      it "returns email error" do
        result = validator.call(params)
        expect(result.success?).to be false
        expect(result.errors[:email]).to be_present
      end
    end

    context "with missing email" do
      let(:params) { { name: "John", password: "password123", age: 25 } }

      it "returns email error" do
        result = validator.call(params)
        expect(result.success?).to be false
        expect(result.errors[:email]).to be_present
      end
    end

    context "with short password" do
      let(:params) { { name: "John", email: "john@example.com", password: "12345", age: 25 } }

      it "returns password error" do
        result = validator.call(params)
        expect(result.success?).to be false
        expect(result.errors[:password]).to be_present
      end
    end

    context "with missing password" do
      let(:params) { { name: "John", email: "john@example.com", age: 25 } }

      it "returns password error" do
        result = validator.call(params)
        expect(result.success?).to be false
        expect(result.errors[:password]).to be_present
      end
    end

    context "with invalid age" do
      let(:params) { { name: "John", email: "john@example.com", password: "password123", age: 200 } }

      it "returns age error" do
        result = validator.call(params)
        expect(result.success?).to be false
        expect(result.errors[:age]).to be_present
      end
    end

    context "with negative age" do
      let(:params) { { name: "John", email: "john@example.com", password: "password123", age: -5 } }

      it "returns age error" do
        result = validator.call(params)
        expect(result.success?).to be false
        expect(result.errors[:age]).to be_present
      end
    end

    context "with multiple errors" do
      let(:params) { { name: "", email: "invalid", password: "123", age: 200 } }

      it "returns all validation errors" do
        result = validator.call(params)
        expect(result.success?).to be false
        expect(result.errors.to_h.keys).to include(:email, :password, :age)
      end
    end
  end
end
