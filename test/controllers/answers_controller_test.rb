require 'test_helper'

class AnswersControllerTest < ActionDispatch::IntegrationTest

  test 'create answer gets rejected without captcha' do
    item = offers(:tworooms)
    assert_no_difference 'ActionMailer::Base.deliveries.size' do
      post answers_url, params: {answer: {message: 'test', mail: 'test@example.com', item_id: item.id, item_type: 'Offer'} }
    end
    assert_response :unprocessable_content
  end

  test 'owners stay in reply mode across language switches and validation errors' do
    [offers(:tworooms), requests(:need_room)].each do |item|
      get polymorphic_path(item, action: :owner_show, token: item.owner_show_token)
      get polymorphic_path(item, locale: :de, reply: 1)
      get response.parsed_body.at_css('a.locale_img')['href']
      assert_select 'html[lang=en] #reply'

      post response.parsed_body.at_css('form#new_answer')['action'],
           params: { answer: { message: 'Hello', mail: 'test@example.com' } }
      assert_response :unprocessable_content
      assert_select '#answer_message', text: 'Hello'
      assert_select '.request-edit-link a[href=?]', polymorphic_path(item, locale: :en, anchor: 'edit-item')
      assert_select 'a.locale_img[href=?]', polymorphic_path(item, locale: :de, reply: 1, anchor: 'reply')
    end
  end

  test 'creating answer sends two mails' do
    item = offers(:tworooms)
    assert_difference 'ActionMailer::Base.deliveries.size', +2 do
      post answers_url, params: {answer: {message: 'test', mail: 'test@example.com', item_id: item.id, item_type: 'Offer'}, stupid_captcha: 'Jesus' }
    end
    assert_redirected_to item, status: :see_other
  end

end
