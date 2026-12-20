class AnswersController < ApplicationController
  include OwnerAccess

  def create
    @reply_item = answer_item
    @answer = @reply_item.answers.build(params.require(:answer).permit(:message, :mail))

    unless (user_signed_in? && current_user.confirmed?) || verify_captcha
      flash.now[:error] = t('captcha.errors.verification_failed')
      return render_item
    end

    return render_item unless @answer.save
    ItemMailer.answer_mail(@answer).deliver_now
    ItemMailer.answer_mail_notification(@answer).deliver_now
    redirect_to @reply_item, status: :see_other, notice: t('answers.success')
  end

  private

  def answer_item
    path = request.path_parameters
    if path[:offer_id]
      model, id = Offer, path[:offer_id]
    elsif path[:request_id]
      model, id = Request, path[:request_id]
    else
      # Older forms posted the listing type and ID to /answers.
      model = { 'Offer' => Offer, 'Request' => Request }[params.dig(:answer, :item_type)]
      raise ActiveRecord::RecordNotFound unless model

      id = params.dig(:answer, :item_id)
    end

    model.visible_for(current_user, model).find(id)
  end

  def render_item
    no_store
    @owner = owner_access?(@reply_item.class, @reply_item.to_param)
    if @reply_item.is_a?(Request)
      @request = @reply_item
      render 'requests/show', status: :unprocessable_content
    else
      @offer = @reply_item
      render 'offers/show', status: :unprocessable_content
    end
  end
end
