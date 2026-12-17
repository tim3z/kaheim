class RequestsController < ApplicationController
  before_action :set_editable_request, only: [:edit, :update, :destroy, :toggle_active, :owner_show]

  def index
    @requests = Request.visible_for(current_user, Request).order(Arel.sql('from_date IS NOT NULL, from_date ASC'), updated_at: :desc)
  end

  def show
    @request = Request.visible_for(current_user, Request).find_by(id: params[:id])
    unless @request
      redirect_to root_path, flash: { error: t('items.no_access') }
    end
  end

  def owner_show
    unless @request.email_confirmed?
      @request.confirm_email!

      Subscription.requests.confirmed.each do |subscriber|
        SubscriptionMailer.new_item_notification(@request, subscriber).deliver_now
      end

      flash.now[:notice] = tm('helpers.email_verified', @request)
    end

    render :owner_show
  end

  def new
    @request = Request.new
  end

  def edit
  end

  def create
    @request = Request.new(request_params)

    if @request.save
      ItemMailer.item_creation_mail(@request).deliver_now
      User.admin.find_each do |admin|
        ItemMailer.admin_notice_mail(@request, admin).deliver_now
      end

      redirect_to created_requests_path, status: :see_other
    else
      render :new, status: :unprocessable_content
    end
  end

  def created
    render 'shared/item_created', locals: { item_type: Request.model_name.human }
  end

  def update
    if @request.update(request_params.except(:email))
      redirect_to owner_show_request_path(@request, token: @request.owner_show_token), status: :see_other, notice: tm('helpers.update_success', @request)
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    @request.destroy
    redirect_to requests_url, status: :see_other
  end

  def toggle_active
    if @request.toggle!(:is_public)
      redirect_to owner_show_request_path(@request, token: @request.owner_show_token), status: :see_other, notice: tm("helpers.#{@request.is_public? ? 'make_public_success' : 'hide_success'}", @request)
    else
      render :show, status: :unprocessable_content
    end
  end

  def request_owner_link
    @request = Request.visible_for(current_user, Request).find_by(id: params[:id])
    ItemMailer.item_edit_link_mail(@request).deliver_now if params[:email] == @request.email
    redirect_to @request, status: :see_other, notice: t('items.request_edit_link.sent_notice')
  end

  private
    def set_editable_request
      @request = GlobalID::Locator.locate_signed(params[:token], for: :owner)
      redirect_to root_path, status: :see_other, flash: { error: t('requests.invalid_token')} unless @request
    end

    # Never trust parameters from the scary internet, only allow the white list through.
    def request_params
      params[:request].permit(:owner_name, :email, :title, :description, :from_date, :to_date, :gender, :no_spam)
    end
end
