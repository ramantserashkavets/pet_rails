# frozen_string_literal: true

class AuthenticationController < ApplicationController
  skip_before_action :verify_authenticity_token

  # POST /auth/register
  def register
    user = User.new(user_params)

    if user.save
      token = JsonWebToken.encode(user_id: user.id)
      render json: {
        token: token,
        user: user.as_json(only: [ :id, :name, :email, :age, :active ])
      }, status: :created
    else
      render json: { error: I18n.t("auth.registration_failed") }, status: :unprocessable_entity
    end
  end

  # POST /auth/login
  def login
    user = User.find_by(email: params[:email])

    if user&.authenticate(params[:password])
      token = JsonWebToken.encode(user_id: user.id)
      render json: {
        token: token,
        user: user.as_json(only: [ :id, :name, :email, :age, :active ])
      }, status: :ok
    else
      render json: { error: I18n.t("auth.invalid_credentials") }, status: :unauthorized
    end
  end

  # POST /auth/verify
  def verify
    token = request.headers["Authorization"]&.split(" ")&.last

    if token.blank?
      render json: { error: I18n.t("auth.no_token") }, status: :unauthorized
      return
    end

    decoded_token = JsonWebToken.decode(token)

    if decoded_token
      user = User.find_by(id: decoded_token[:user_id])

      if user
        render json: {
          valid: true,
          user: user.as_json(only: [ :id, :name, :email, :age, :active ])
        }, status: :ok
      else
        render json: { valid: false, error: I18n.t("auth.user_not_found") }, status: :not_found
      end
    else
      render json: { valid: false, error: I18n.t("auth.invalid_token") }, status: :unauthorized
    end
  end

  private

  def user_params
    params.permit(:name, :email, :password, :password_confirmation, :age, :active)
  end
end
