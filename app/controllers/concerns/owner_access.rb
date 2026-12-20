module OwnerAccess
  private

  def remember_owner(item)
    # Scope the cookie to this listing. Verify the type and ID again on every request.
    cookies.encrypted[:kaheim_owner] = {
      value: [item.class.name, item.to_param],
      path: polymorphic_path(item, locale: nil),
      expires: 131.days.from_now, # 31 days online plus the 100-day reactivation window
      httponly: true, same_site: :lax, secure: request.ssl?
    }
  end

  def destroy_owned_item(item)
    path = polymorphic_path(item, locale: nil)
    cookies.delete(:kaheim_owner, path: path) if item.destroy
  end

  def owner_access?(model, id = params[:id])
    cookies.encrypted[:kaheim_owner] == [model.name, id]
  end

  def listing_for_display(model)
    @owner = owner_access?(model)
    scope = owner_view? ? model : model.visible_for(current_user, model)
    item = scope.find_by(id: params[:id])
    @reply_item = item if params[:reply] == "1"
    item
  end

  def owner_view?
    # An explicit reply link still opens the public form, even for the owner.
    @owner && params[:reply] != "1"
  end

  def item_from_owner_link(model)
    return unless params[:token].is_a?(String)

    item = GlobalID::Locator.locate_signed(params[:token], for: :owner, only: model)
    item if item && item.to_param == params[:id]
  rescue ActiveRecord::RecordNotFound
    nil
  end

  def editable_item(model)
    if params.key?(:token)
      item = item_from_owner_link(model)
    elsif owner_access?(model)
      item = model.find_by(id: params[:id])
    end

    unless item
      redirect_to root_path, status: :see_other, alert: t("#{controller_name}.invalid_token")
      return
    end

    # Accept edit links and forms from before the switch to clean URLs.
    if params.key?(:token) && action_name != "destroy"
      remember_owner(item)
      redirect_to edit_polymorphic_path(item), status: :see_other if action_name == "edit"
    end
    item
  end

  def open_owner_link(model)
    item = item_from_owner_link(model)
    unless item
      return head :forbidden if request.post?

      return redirect_to root_path, status: :see_other, alert: t("#{controller_name}.invalid_token")
    end

    remember_owner(item)
    # Old localStorage keys are exchanged without reconfirming the listing.
    return head :no_content if request.post?

    flash[:notice] = tm('helpers.email_verified', item) if item.confirm_and_notify_subscribers!
    redirect_to item, status: :see_other
  end
end
