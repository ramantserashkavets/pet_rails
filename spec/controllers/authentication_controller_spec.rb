# frozen_string_literal: true

require "rails_helper"

RSpec.describe AuthenticationController, type: :controller do
  let(:valid_attributes) do
    {
      name: "Test User",
      email: "test@example.com",
      password: "password123",
      password_confirmation: "password123",
      age: 25,
      active: true
    }
  end

  let(:invalid_attributes) do
    {
      name: "",
      email: "invalid-email",
      password: "123",
      age: 200
    }
  end

  describe "POST #register" do
    context "with valid parameters" do
      it "creates a new user" do
        expect {
          post :register, params: valid_attributes
        }.to change(User, :count).by(1)
      end

      it "returns a token and user data" do
        post :register, params: valid_attributes
        expect(response).to have_http_status(:created)
        json = JSON.parse(response.body)
        expect(json["token"]).to be_present
        expect(json["user"]["email"]).to eq("test@example.com")
      end

      it "sets JWT cookie" do
        post :register, params: valid_attributes
        expect(cookies.signed[:jwt]).to be_present
      end
    end

    context "with invalid parameters" do
      it "returns validation errors" do
        post :register, params: invalid_attributes
        expect(response).to have_http_status(:unprocessable_entity)
        json = JSON.parse(response.body)
        expect(json["errors"]).to be_present
      end

      it "does not create a user" do
        expect {
          post :register, params: invalid_attributes
        }.not_to change(User, :count)
      end
    end

    context "with duplicate email" do
      before { User.create!(valid_attributes) }

      it "returns an error" do
        post :register, params: valid_attributes
        expect(response).to have_http_status(:unprocessable_entity)
        json = JSON.parse(response.body)
        expect(json["error"]).to be_present
      end
    end
  end

  describe "POST #login" do
    let!(:user) { User.create!(valid_attributes) }

    context "with valid credentials" do
      it "returns a token and user data" do
        post :login, params: { email: user.email, password: "password123" }
        expect(response).to have_http_status(:ok)
        json = JSON.parse(response.body)
        expect(json["token"]).to be_present
        expect(json["user"]["id"]).to eq(user.id)
      end

      it "sets JWT cookie" do
        post :login, params: { email: user.email, password: "password123" }
        expect(cookies.signed[:jwt]).to be_present
      end
    end

    context "with invalid email" do
      it "returns unauthorized error" do
        post :login, params: { email: "wrong@example.com", password: "password123" }
        expect(response).to have_http_status(:unauthorized)
        json = JSON.parse(response.body)
        expect(json["error"]).to be_present
      end
    end

    context "with invalid password" do
      it "returns unauthorized error" do
        post :login, params: { email: user.email, password: "wrongpassword" }
        expect(response).to have_http_status(:unauthorized)
        json = JSON.parse(response.body)
        expect(json["error"]).to be_present
      end
    end
  end

  describe "POST #verify" do
    let!(:user) { User.create!(valid_attributes) }
    let(:valid_token) { JsonWebToken.encode(user_id: user.id) }

    context "with valid token" do
      it "returns user data" do
        request.headers["Authorization"] = "Bearer #{valid_token}"
        post :verify
        expect(response).to have_http_status(:ok)
        json = JSON.parse(response.body)
        expect(json["valid"]).to be true
        expect(json["user"]["id"]).to eq(user.id)
      end
    end

    context "with invalid token" do
      it "returns unauthorized error" do
        request.headers["Authorization"] = "Bearer invalid_token"
        post :verify
        expect(response).to have_http_status(:unauthorized)
        json = JSON.parse(response.body)
        expect(json["valid"]).to be false
      end
    end

    context "without token" do
      it "returns unauthorized error" do
        post :verify
        expect(response).to have_http_status(:unauthorized)
        json = JSON.parse(response.body)
        expect(json["valid"]).to be false
      end
    end
  end

  describe "POST #logout" do
    it "deletes the JWT cookie" do
      cookies.signed[:jwt] = "some_token"
      post :logout
      expect(response).to have_http_status(:ok)
      expect(cookies[:jwt]).to be_nil
    end

    it "returns success message" do
      post :logout
      json = JSON.parse(response.body)
      expect(json["message"]).to be_present
    end
  end
end
