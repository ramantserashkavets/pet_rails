# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Users", type: :request do
  let(:user) { User.create!(name: "Test", email: "test@example.com", password: "password123", age: 25) }
  let(:valid_token) { JsonWebToken.encode(user_id: user.id) }

  describe "GET /users/index" do
    context "with valid authorization" do
      it "returns a successful response" do
        get "/users/index", headers: { "Authorization" => "Bearer #{valid_token}" }
        expect(response).to have_http_status(:success)
      end
    end

    context "without authorization" do
      it "returns unauthorized" do
        get "/users/index"
        expect(response).to have_http_status(:unauthorized)
      end
    end
  end
end
