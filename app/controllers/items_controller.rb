class ItemsController < ApplicationController
  before_action :require_login, only: %i[new create]
  before_action :set_item, only: %i[show]

  def index
    @facilities = Facility.order(:name)
    @items = Item.filter(params.permit(:keyword, :facility_id, :category, :status))
  end

  def show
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
