class RegistrationsController < ApplicationController
  def new
    @user = User.new(role: "student")
    @facilities = Facility.order(:name)
  end

  def create
    @user = User.new(user_params)
    @user.verified = false
    @user.verification_code = format("%06d", SecureRandom.random_number(1_000_000))
    @facilities = Facility.order(:name)
    if @user.save
      session[:pending_user_id] = @user.id
      redirect_to verify_registration_path
    else
      render :new, status: :unprocessable_entity
    end
  end

  def verify
    @user = pending_user
    return redirect_to new_registration_path, alert: "Sign up first" unless @user
    return redirect_to root_path if @user.verified?
  end

  def confirm
    @user = pending_user
    return redirect_to new_registration_path, alert: "Sign up first" unless @user

    if @user.verification_code.present? && @user.verification_code == params[:code].to_s
      @user.update!(verified: true, verification_code: nil)
      session.delete(:pending_user_id)
      session[:user_id] = @user.id
      redirect_to root_path, notice: "Account verified"
    else
      redirect_to verify_registration_path, alert: "Wrong code"
    end
  end

  private
    def pending_user
      User.find_by(id: session[:pending_user_id])
    end

    def user_params
      params.require(:user).permit(:email, :password, :role, :facility_id)
    end
end
