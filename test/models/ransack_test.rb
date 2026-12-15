require 'test_helper'

class RansackTest < ActiveSupport::TestCase
  test 'admin filters accept listing fields and user email' do
    assert_equal 2, Offer.ransack!(title_cont: 'Flat', rent_lteq: 900).conditions.size
    assert_equal 1, Request.ransack!(owner_name_cont: 'Sam').conditions.size
    assert_equal 1, User.ransack!(email_cont: 'example.org').conditions.size
  end

  test 'admin searches reject credentials and associated records' do
    assert_raises(Ransack::InvalidSearchError) { User.ransack!(encrypted_password_eq: 'secret') }
    [Offer, Request].each do |model|
      assert_raises(Ransack::InvalidSearchError) { model.ransack!(item_reactivator_token_eq: 'secret') }
      assert_raises(Ransack::InvalidSearchError) { model.ransack!(answers_message_cont: 'private') }
    end
  end
end
