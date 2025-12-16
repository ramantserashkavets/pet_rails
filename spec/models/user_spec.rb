# frozen_string_literal: true

require "rails_helper"

RSpec.describe User, type: :model do
  describe "validations" do
    let(:valid_attributes) do
      {
        name: "Test User",
        email: "test@example.com",
        password: "password123",
        password_confirmation: "password123",
        age: 25
      }
    end

    it "creates user with valid attributes" do
      user = User.new(valid_attributes)
      expect(user).to be_valid
    end

    it "requires email" do
      user = User.new(valid_attributes.except(:email))
      expect(user).not_to be_valid
      expect(user.errors[:email]).to include("can't be blank")
    end

    it "requires valid email format" do
      user = User.new(valid_attributes.merge(email: "invalid-email"))
      expect(user).not_to be_valid
      expect(user.errors[:email]).to include("is invalid")
    end

    it "requires password" do
      user = User.new(valid_attributes.except(:password))
      expect(user).not_to be_valid
      expect(user.errors[:password]).to include("can't be blank")
    end

    it "requires password minimum length" do
      user = User.new(valid_attributes.merge(password: "123", password_confirmation: "123"))
      expect(user).not_to be_valid
      expect(user.errors[:password]).to include("is too short (minimum is 6 characters)")
    end

    it "requires unique email" do
      User.create!(valid_attributes)
      user = User.new(valid_attributes)
      expect(user).not_to be_valid
      expect(user.errors[:email]).to include("has already been taken")
    end
  end

  describe "#authenticate" do
    let(:user) { User.create!(name: "Test", email: "test@example.com", password: "password123", age: 25) }

    it "returns user when password is correct" do
      expect(user.authenticate("password123")).to eq(user)
    end

    it "returns false when password is incorrect" do
      expect(user.authenticate("wrongpassword")).to be false
    end
  end
end
