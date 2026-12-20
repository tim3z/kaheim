class OffersController < ApplicationController
  include OwnerAccess

  before_action :no_store, only: [:show, :owner_show, :edit, :update, :toggle_active, :destroy]
  before_action :set_editable_offer, only: [:edit, :update, :destroy, :toggle_active]

  def index
    @offers = Offer.visible_for(current_user, Offer).order(from_date: :asc, updated_at: :desc)
  end

  def show
    @offer = listing_for_display(Offer)
    return redirect_to root_path, flash: { error: t('items.no_access') } unless @offer

    render :owner_show if owner_view?
  end

  def owner_show
    open_owner_link(Offer)
  end

  def new
    @offer = Offer.new
  end

  def edit
  end

  def create
    @offer = Offer.new(offer_params)

    if @offer.save
      ItemMailer.item_creation_mail(@offer).deliver_now
      User.admin.find_each do |admin|
        ItemMailer.admin_notice_mail(@offer, admin).deliver_now
      end

      redirect_to created_offers_path, status: :see_other
    else
      render :new, status: :unprocessable_content
    end
  end

  def created
    render 'shared/item_created', locals: { item_type: Offer.model_name.human }
  end

  def update
    if @offer.update(offer_params.except(:email))
      remember_owner(@offer)
      redirect_to @offer, status: :see_other, notice: tm('helpers.update_success', @offer)
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    destroy_owned_item(@offer)
    redirect_to offers_url, status: :see_other
  end

  def toggle_active
    if @offer.toggle!(:is_public)
      remember_owner(@offer)
      redirect_to @offer, status: :see_other, notice: tm("helpers.#{@offer.is_public? ? 'make_public_success' : 'hide_success'}", @offer)
    else
      render :show, status: :unprocessable_content
    end
  end

  def request_owner_link
    @offer = Offer.visible_for(current_user, Offer).find_by(id: params[:id])
    ItemMailer.item_edit_link_mail(@offer).deliver_now if params[:email] == @offer.email
    redirect_to @offer, status: :see_other, notice: t('items.request_edit_link.sent_notice')
  end

  private
    def set_editable_offer
      @offer = editable_item(Offer)
    end

    # Never trust parameters from the scary internet, only allow the white list through.
    def offer_params
      params[:offer].permit(:owner_name, :email, :title, :description, :rent, :size, :gender, :from_date, :to_date, :district, :street, :zip_code)
    end
end
