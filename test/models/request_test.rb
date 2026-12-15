require 'test_helper'

class RequestTest < ActiveSupport::TestCase
  test 'whitespace around a single word does not count as a second word' do
    request = requests(:need_room)
    request.description = "  Wohnung  \n"
    assert_not request.valid?
    assert request.errors.of_kind?(:description, :invalid)
  end

  test 'description can span multiple lines' do
    request = requests(:need_room)
    request.description = "Suche\nWohnung\nin Karlsruhe."
    assert request.valid?, request.errors.full_messages.to_sentence
  end
end
