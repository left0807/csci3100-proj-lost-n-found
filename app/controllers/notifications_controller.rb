class NotificationsController < ApplicationController
  def index
    raise Item::Denied unless current_user&.staff?

    @notifications = current_user.facility.notifications.order(created_at: :desc)
  end
end
