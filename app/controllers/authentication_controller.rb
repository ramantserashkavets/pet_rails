# frozen_string_literal: true

class AuthenticationController < ApplicationController
  skip_before_action :verify_authenticity_token

  # POST /auth/register
  def register
    result = Domains::User::Base.new.create(user_params)

    if result[:success]
      token = JsonWebToken.encode(user_id: result[:user].id)
      cookies.signed[:jwt] = { value: token, httponly: true, expires: 24.hours.from_now }
      render json: {
        token: token,
        user: result[:user].as_json(only: [ :id, :name, :email, :age, :active ])
      }, status: :created
    elsif result[:error]
      render json: { error: result[:error] }, status: :unprocessable_entity
    else
      render json: { error: I18n.t("auth.registration_failed"), errors: result[:errors] }, status: :unprocessable_entity
    end
  end

  # POST /auth/login
  def login
    result = Domains::User::Authenticate.new.by_credentials(params[:email], params[:password])

    if result[:success]
      token = JsonWebToken.encode(user_id: result[:user].id)
      cookies.signed[:jwt] = { value: token, httponly: true, expires: 24.hours.from_now }
      render json: {
        token: token,
        user: result[:user].as_json(only: [ :id, :name, :email, :age, :active ])
      }, status: :ok
    else
      render json: { error: result[:error] }, status: :unauthorized
    end
  end

  # POST /auth/verify
  def verify
    token = request.headers["Authorization"]&.split(" ")&.last
    result = Domains::User::Authenticate.new.by_token(token)

    if result[:success]
      render json: {
        valid: true,
        user: result[:user].as_json(only: [ :id, :name, :email, :age, :active ])
      }, status: :ok
    else
      render json: { valid: false, error: result[:error] }, status: :unauthorized
    end
  end

  # POST /auth/logout
  def logout
    cookies.delete(:jwt)
    render json: { message: I18n.t("auth.logged_out") }, status: :ok
  end

  private

  def user_params
    params.permit(:name, :email, :password, :password_confirmation, :age, :active).to_h.symbolize_keys
  end
end
