class UsersController < ApplicationController
  include Authorizable

  def index
    render json: {}
  end

  def show
    user = ::Domains::User::Base.new.find(params[:id])
    render json: user
  end
end
