class HomeController < ApplicationController
  def index
  end

  def privacy_policy
  end

  def contact_us

  end

  def how_to

  end

  def send_mail
    if params[:name].present? && params[:email].present? && params[:message].present?
      name = params[:name]
      email = params[:email]
      message = params[:message]
      ApplicationMailer.contact_us_mail(name, email, message).deliver_later
      flash[:success] = 'Message sent successfully'
      redirect_to root_path
    end
  end

  def accept_cookies
    cookies[:is_cookies_accepted] = true
  end
end
