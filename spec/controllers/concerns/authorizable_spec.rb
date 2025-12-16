# frozen_string_literal: true

require "rails_helper"

RSpec.describe Authorizable, type: :controller do
  controller(ApplicationController) do
    include Authorizable

    before_action :authorize_request

    def index
      render json: { message: "Authorized" }
    end
  end

  let(:user) { User.create!(name: "Test", email: "test@example.com", password: "password123", age: 25) }
  let(:valid_token) { JsonWebToken.encode(user_id: user.id) }

  before do
    routes.draw { get "index" => "anonymous#index" }
  end

  describe "#authorize_request" do
    context "with valid Authorization header" do
      it "sets current_user and allows request" do
        request.headers["Authorization"] = "Bearer #{valid_token}"
        get :index
        expect(response).to have_http_status(:ok)
        expect(controller.send(:current_user)).to eq(user)
      end
    end

    context "with valid JWT cookie" do
      it "sets current_user and allows request" do
        cookies.signed[:jwt] = valid_token
        get :index
        expect(response).to have_http_status(:ok)
        expect(controller.send(:current_user)).to eq(user)
      end
    end

    context "with both header and cookie (header takes precedence)" do
      let(:another_user) { User.create!(name: "Another", email: "another@example.com", password: "password123", age: 30) }
      let(:another_token) { JsonWebToken.encode(user_id: another_user.id) }

      it "uses Authorization header token" do
        request.headers["Authorization"] = "Bearer #{valid_token}"
        cookies.signed[:jwt] = another_token
        get :index
        expect(response).to have_http_status(:ok)
        expect(controller.send(:current_user)).to eq(user)
      end
    end

    context "without token" do
      it "returns unauthorized error" do
        get :index
        expect(response).to have_http_status(:unauthorized)
        json = JSON.parse(response.body)
        expect(json["errors"]).to be_present
      end
    end

    context "with invalid token" do
      it "returns unauthorized error" do
        request.headers["Authorization"] = "Bearer invalid_token"
        get :index
        expect(response).to have_http_status(:unauthorized)
      end
    end

    context "with expired token" do
      let(:expired_token) { JsonWebToken.encode({ user_id: user.id }, 1.second.ago) }

      it "returns unauthorized error" do
        sleep(1)
        request.headers["Authorization"] = "Bearer #{expired_token}"
        get :index
        expect(response).to have_http_status(:unauthorized)
      end
    end

    context "with token for non-existent user" do
      let(:invalid_user_token) { JsonWebToken.encode(user_id: 99999) }

      it "returns unauthorized error" do
        request.headers["Authorization"] = "Bearer #{invalid_user_token}"
        get :index
        expect(response).to have_http_status(:unauthorized)
      end
    end
  end
end
