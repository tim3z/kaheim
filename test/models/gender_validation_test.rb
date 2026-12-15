require 'test_helper'

class GenderValidationTest < ActiveSupport::TestCase
  [Offer, Request].each do |model|
    test "#{model} treats unknown and missing genders as validation errors" do
      ['unknown', nil].each do |value|
        item = model.new(gender: value)
        assert_not item.valid?
        assert item.errors.of_kind?(:gender, :inclusion)
      end
    end
  end
end
