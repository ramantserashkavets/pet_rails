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
    token ||= cookies.signed[:jwt]

    result = Domains::User::Authenticate.new.by_token(token)

    if result[:success]
      @current_user = result[:user]
    else
      render json: { errors: result[:error] }, status: :unauthorized
    end
  end

  def current_user
    @current_user
  end
end
