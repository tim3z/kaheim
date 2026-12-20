module ApplicationHelper
  def language_path(locale)
    return url_for(locale: locale) unless @reply_item

    polymorphic_path(@reply_item, locale: locale, reply: 1, anchor: 'reply')
  end

  def unsaved_changes_data
    {
      controller: "unsaved-changes",
      action: "beforeunload@window->unsaved-changes#unload turbo:before-visit@document->unsaved-changes#visit " \
              "turbo:submit-start->unsaved-changes#submitting turbo:submit-end->unsaved-changes#submitted",
      unsaved_changes_message_value: t("unsaved_changes"),
      unsaved_changes_invalid_value: response.status == 422
    }
  end

	def translate_with_model(key, model, options = {})
    model = model.class unless model.class == Class
		options[:model] = model.model_name.human(count: options[:count] || 1)
		translate key, **options
	end
	alias :tm :translate_with_model
end
