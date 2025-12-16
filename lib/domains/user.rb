# frozen_string_literal: true

module Domains
  class User
    def all
      ::User.all
    end

    def find(id)
      ::User.find(id)
    end
  end
end
