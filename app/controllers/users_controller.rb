class UsersController < ApplicationController
  include Authorizable

  def index
    users = ::Domains::User.new.all
    render json: users
  end

  def show
    user = ::Domains::User.new.find(params[:id])
    render json: user
  end
end
