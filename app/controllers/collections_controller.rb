class CollectionsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_collection,
                only: [ :show, :edit, :update, :destroy ]

  before_action :ensure_custom_collection,
                only: [ :edit, :update, :destroy ]

  def index
    redirect_to profile_path(current_user.profile, tab: "collections")
  end

  def show
    @posts = @collection.posts
                        .accessible_by(current_ability, :read)
                        .recent
    @events = @collection.events.order(:date)
  end

  def new
    @collection = current_user.collections.new
    authorize! :create, @collection
  end

  def edit
  end

  def create
    @collection = current_user.collections.new(collection_params)
    @collection.collection_type = "custom"

    authorize! :create, @collection

    if @collection.save
      redirect_to @collection, notice: "Коллекция создана"
    else
      render :new, status: :unprocessable_content
    end
  end

  def update
    if @collection.update(collection_params)
      redirect_to @collection, notice: "Коллекция обновлена"
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    @collection.destroy!

    redirect_to collections_path,
                notice: "Коллекция удалена",
                status: :see_other
  end

  private

  def set_collection
    @collection = current_user.collections.find(params[:id])
    authorize! :manage, @collection
  end

  def ensure_custom_collection
    if @collection.saved?
      redirect_to @collection,
                  alert: "Стандартную коллекцию нельзя изменить или удалить",
                  status: :see_other
    end
  end

  def collection_params
    params.require(:collection).permit(:title, :description)
  end
end
