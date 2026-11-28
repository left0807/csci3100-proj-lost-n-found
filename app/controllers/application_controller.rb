class ApplicationController < ActionController::Base
  helper_method :current_user

  private
    def current_user
      return @current_user if defined?(@current_user)

      @current_user = User.find_by(id: session[:user_id]) if session[:user_id]
    end

    def require_login
      redirect_to new_session_path, alert: "Log in first" unless current_user
    end
end
