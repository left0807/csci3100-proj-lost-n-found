class NotificationsController < ApplicationController
  def index
    raise Item::Denied unless current_user

    @notifications = if current_user.staff?
      Notification.where(facility_id: current_user.facility_ids, user_id: nil).includes(:item).order(created_at: :desc)
    else
      current_user.notifications.includes(:item).order(created_at: :desc)
    end
  end
end
