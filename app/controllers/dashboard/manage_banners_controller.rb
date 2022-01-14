class Dashboard::ManageBannersController < Dashboard::BaseController
  before_action :set_advertise_banner, only: %i[ show edit update destroy ]
  before_action :set_statuses, only: %i[ new edit ]

  def index
    if policy(AdvertiseBanner).index?
      @advertise_banners = AdvertiseBanner.all
    else
      flash[:error] = "You are not authorized."
      redirect_back fallback_location: root_path
    end
  end

  def show
    unless policy(AdvertiseBanner).show?
      flash[:error] = "You are not authorized."
      redirect_back fallback_location: root_path
    end
  end

  def new
    @advertise_banner = AdvertiseBanner.new
    unless policy(AdvertiseBanner).new?
      flash[:error] = "You are not authorized."
      redirect_back fallback_location: root_path
    end
  end

  def edit
    unless policy(AdvertiseBanner).edit?
      flash[:error] = "You are not authorized."
      redirect_back fallback_location: root_path
    end
  end

  def create
    if policy(AdvertiseBanner).create?
      @advertise_banner = AdvertiseBanner.new(advertise_banner_params)
      if @advertise_banner.save
        redirect_to dashboard_manage_banner_path(@advertise_banner), notice: "Banner was successfully created."
      else
        render :new, status: :unprocessable_entity
      end
    else
      flash[:error] = "You are not authorized."
      redirect_back fallback_location: root_path
    end
  end

  def update
    if policy(AdvertiseBanner).update?
      if @advertise_banner.update(advertise_banner_params)
        redirect_to dashboard_manage_banner_path(@advertise_banner), notice: "Banner was successfully updated."
      else
        render :edit, status: :unprocessable_entity
      end
    else
      flash[:error] = "You are not authorized."
      redirect_back fallback_location: root_path
    end
  end

  def destroy
    if policy(AdvertiseBanner).destroy?
      @advertise_banner.destroy
      redirect_to dashboard_manage_banners_path, notice: "Banner was successfully destroyed."
    else
      flash[:error] = "You are not authorized."
      redirect_back fallback_location: root_path
    end
  end

  private

  def set_advertise_banner
    @advertise_banner = AdvertiseBanner.find(params[:id])
  end

  def set_statuses
    @statuses = AdvertiseBanner.statuses.keys.map { |status| [status.humanize.titleize, status] }
  end

  def advertise_banner_params
    params.require(:advertise_banner).permit(:name, :banner, :status)
  end
end
