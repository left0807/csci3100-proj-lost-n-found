class ClaimsController < ApplicationController
  def create
    raise Item::Denied unless current_user

    @item = Item.find(params[:item_id])
    Claim.file!(item: @item, user: current_user, **claim_attributes)
    redirect_to @item, notice: "Claim submitted"
  rescue Claim::NotAllowed, ActiveRecord::RecordInvalid => error
    message = error.is_a?(ActiveRecord::RecordInvalid) ? error.record.errors.full_messages.to_sentence : error.message
    redirect_to @item, alert: message
  end

  private
    def claim_attributes
      params.require(:claim).permit(:email, :student_id, :evidence).to_h.symbolize_keys
    end
end
