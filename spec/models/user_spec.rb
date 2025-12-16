require 'rails_helper'

RSpec.describe Domains::User, type: :model do
  it 'retrieves all users' do
    user1 = User.create!
    user2 = User.create!
    users = Domains::User.new.all
    binding.pry
    expect(users).to include(user1, user2)
  end
end
