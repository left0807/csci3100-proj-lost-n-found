class ItemsController < ApplicationController
  before_action :require_login, only: %i[new create manage collect end_window]
  before_action :set_item, only: %i[show manage collect end_window]

  def index
    @facilities = Facility.order(:name)
    @items = Item.filter(params.permit(:keyword, :facility_id, :category, :status))
  end

  def show
  end

  def manage
    raise Item::Denied unless current_user.staff_of?(@item.facility)
  end

  def collect
    @item.collect!(current_user)
    redirect_to manage_item_path(@item), notice: "Marked collected"
  rescue Item::NotAllowed => e
    redirect_to manage_item_path(@item), alert: e.message
  end

  def end_window
    raise Item::Denied unless current_user.staff_of?(@item.facility)

    if params[:end_now] == "1"
      @item.end_claim_window_now!
    else
      @item.update!(claim_window_ends_at: params[:claim_window_ends_at])
    end
    redirect_to manage_item_path(@item), notice: "Claim window updated"
  rescue Item::NotAllowed => e
    redirect_to manage_item_path(@item), alert: e.message
  end

  def new
    raise Item::Denied unless current_user.staff?

    @item = Item.new(found_on: Date.current)
  end

  def create
    raise Item::Denied unless current_user.staff?

    @item = Item.new(item_params)
    @item.facility = current_user.facility
    @item.user = current_user
    @item.status = "available"
    if @item.save
      redirect_to @item, notice: "Item logged"
    else
      render :new, status: :unprocessable_entity
    end
  end

  private
    def set_item
      @item = Item.find(params[:id])
    end

    def item_params
      params.require(:item).permit(
        :description, :photo, :category, :found_place, :latitude, :longitude,
        :owner_name, :owner_student_id, :storage_place, :staff_note, :found_on,
        :claim_window_ends_at
      )
    end
end
