# frozen_string_literal: true

module Authorizable
  extend ActiveSupport::Concern

  included do
    before_action :authorize_request
  end

  private

  def authorize_request
    header = request.headers["Authorization"]
    token = header.split(" ").last if header

    unless token
      render json: { errors: I18n.t("auth.no_token") }, status: :unauthorized
      return
    end

    begin
      @decoded = JsonWebToken.decode(token)
      unless @decoded
        render json: { errors: I18n.t("auth.invalid_token") }, status: :unauthorized
        return
      end

      @current_user = User.find(@decoded[:user_id])
    rescue ActiveRecord::RecordNotFound => e
      render json: { errors: I18n.t("auth.user_not_found") }, status: :unauthorized
    rescue => e
      render json: { errors: I18n.t("auth.invalid_token") }, status: :unauthorized
    end
  end

  def current_user
    @current_user
  end
end
