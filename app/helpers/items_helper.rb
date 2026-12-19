module ItemsHelper
  def listing_title_link(item)
    link_to item.title, item, data: {
      action: "click->details#openTitle",
      owner_key: "#{item.model_name.param_key}-#{item.id}",
      owner_path: polymorphic_path(item, action: :owner_show)
    }
  end

  def badges_for item
    result = +''
    result << content_tag(:span, t('helpers.hidden'), class: 'badge text-bg-secondary') << ' ' unless item.is_public?
    result << content_tag(:span, t('items.outdated'), class: 'badge text-bg-danger') << ' ' if item.outdated?
    result << content_tag(:span, t('items.unconfirmed'), class: 'badge text-bg-danger') << ' ' unless item.email_confirmed_at
    result.html_safe
  end

  def gender_icon gender
    case gender
      when 'female'
        content_tag(:i, '', class: 'fa fa-female')
      when 'male'
        content_tag(:i, '', class: 'fa fa-male')
      else
        content_tag :span, content_tag(:i, '', class: 'fa fa-female') + '/' + content_tag(:i, '', class: 'fa fa-male'), class: 'dontcare'
    end
  end

  def gender_select value
    content_tag(:button, id: 'gender-select-button', type: 'button', class: 'btn btn-outline-secondary border dropdown-toggle', 'data-bs-toggle' => 'dropdown', 'aria-expanded' => 'false') do
      gender_icon(value)
    end <<
    content_tag(:ul, class: 'dropdown-menu dropdown-menu-auto', role: 'menu', data: { turbo: false }) do
      %w(female male dontcare).map do |gender|
        content_tag(:li, class: 'gender-select-item', data: { gender: gender, action: 'click->gender#choose' }) do
          link_to '#', class: 'dropdown-item' do
            content_tag :span, class: 'gender-label' do
              gender_icon gender
            end
          end
        end
      end.join.html_safe
    end
  end
end
