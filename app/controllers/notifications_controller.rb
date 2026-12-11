class NotificationsController < ApplicationController
  def index
    raise Item::Denied unless current_user&.staff?

    @notifications = Notification.where(facility_id: current_user.facility_ids).includes(:item).order(created_at: :desc)
  end
end
