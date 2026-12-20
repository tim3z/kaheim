require 'test_helper'

class OwnerLinksTest < ActionDispatch::IntegrationTest
  test 'owner pages accept links issued with Rails 6.1 defaults' do
    keys = ActiveSupport::KeyGenerator.new(
      Rails.application.secret_key_base, iterations: 1000, hash_digest_class: OpenSSL::Digest::SHA1
    )
    verifier = GlobalID::Verifier.new(keys.generate_key('signed_global_ids'))

    visitor = open_session
    [offers(:roommate_wanted), requests(:need_room2)].each do |item|
      token = item.to_sgid(for: :owner, expires_in: nil, verifier: verifier).to_s
      get polymorphic_url(item, action: :owner_show, token: token)
      assert_redirected_to item, status: :see_other
      follow_redirect!
      assert_response :success
      assert_select '#edit-item[href=?]', edit_polymorphic_path(item)
      assert_not_includes response.body, token

      visitor.get polymorphic_path(item)
      visitor.assert_response :success
      visitor.assert_select '#edit-item', 0
      visitor.get edit_polymorphic_path(item)
      visitor.assert_redirected_to root_path
    end
  end
end
