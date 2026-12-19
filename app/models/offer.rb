class Offer < ApplicationRecord
  include Item

  def self.ransackable_attributes(auth_object = nil)
    super + %w[rent size district street zip_code]
  end

  validates_presence_of :title, :description, :from_date, :rent, :size, :street, :zip_code
  validates_length_of :title, maximum: 140
  validates_length_of :district, maximum: 255

  enum :gender, { dontcare: 0, female: 1, male: 2 }, validate: true
end
