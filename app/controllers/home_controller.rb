class HomeController < ApplicationController
  before_action :set_how_to, only: :how_to
  before_action :set_sports, only: [:privacy_policy, :contact_us, :how_to]
  def index
    @sports = Sport.sorted.where.not(short_name: nil)
  end

  def privacy_policy
  end

  def contact_us

  end

  def how_to
    @how_to_categories = HowToCategory.joins(:how_tos).includes(:how_tos).order(id: :asc).order("how_tos.sort_order asc").order("how_tos.title asc")
    @url = @how_to.video_url if @how_to.present? && @how_to.video_url.present?
    @url ||= HowTo.joins(:how_to_category).order(id: :asc).order("how_tos.sort_order asc").order("how_tos.title asc").first&.video_url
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

  private

  def set_how_to
    @how_to = HowTo.find_by(id: params[:id]) if params[:id].present?
  end

  def set_sports
    @sports = Sport.sorted.where.not(short_name: nil)
  end
end
