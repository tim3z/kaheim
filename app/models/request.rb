class Request < ApplicationRecord
  include Item
  include CreationSpamCheck

  validates_presence_of :title, :description
  validates_length_of :title, maximum: 140

  validates :description, format: { with: /\A\s*\S+\s+\S.*\z/m, message: "at least two words" }

  enum :gender, { dontcare: 0, female: 1, male: 2 }, validate: true

end
