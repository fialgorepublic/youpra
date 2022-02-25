class Dashboard::HowToController < Dashboard::BaseController
  before_action :set_how_to, only: %i[ show edit update destroy ]
  before_action :set_how_to_categories, only: %i[ new edit create update ]

  def index
    authorize HowTo

    @how_tos = HowTo.joins(:how_to_category).order(:'how_to_categories.name').order(:sort_order)
  end

  def show
    authorize @how_to
  end

  def new
    authorize HowTo

    @how_to = HowTo.new
  end

  def edit
    authorize @how_to
  end

  def create
    authorize HowTo

    @how_to = HowTo.new(how_to_params)
    if @how_to.save
      redirect_to dashboard_how_to_index_path, notice: "How to item was successfully created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    authorize @how_to

    if @how_to.update(how_to_params)
      redirect_to dashboard_how_to_index_path, notice: "How to item was successfully updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize @how_to

    @how_to.destroy
    redirect_to dashboard_how_to_index_path, notice: "How to item  was successfully destroyed."
  end

  private

  def set_how_to
    @how_to = HowTo.find(params[:id])
  end

  def set_how_to_categories
    @how_to_categories = HowToCategory.all.collect { |c| [c.name, c.id] }
  end

  def how_to_params
    params.require(:how_to).permit(:title, :video_url, :how_to_category_id, :sort_order)
  end
end
