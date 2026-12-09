class PostsController < ApplicationController
  layout :posts_layout

  before_action :authenticate_user!
  before_action :set_post, only: [ :show, :edit, :update, :destroy ]
  before_action :set_available_events,
              only: [ :new, :edit, :create, :update ]
  before_action :set_collections, only: [ :index, :show ]

  def index
    @posts = Post.approved.recent
    @category = params[:category].presence_in(Post::CATEGORIES)

    if @category.present?
      @posts = @posts.tagged_with(
        @category, on: :categories
      )
    end
  end

  def mine
    @my_posts = true
    @posts = current_user.posts.order(created_at: :desc)
    @category = params[:category].presence_in(Post::CATEGORIES)

    if @category.present?
      @posts = @posts.tagged_with(
        @category, on: :categories
      )
    end

    render :index
  end

  def show
    authorize! :read, @post
  end

  def new
    @post = Post.new
    authorize! :create, @post
  end

  def edit
    authorize! :update, @post
  end

  def create
    @post = current_user.posts.new(post_params)
    @post.status = "approved"

    authorize! :create, @post

    if @post.save
      redirect_to post_path(@post, from: ("admin" if admin_post_view?)), notice: "Пост опубликован"
    else
      render :new, status: :unprocessable_content
    end
  end

  def update
    authorize! :update, @post

    if @post.update(post_params)
      redirect_to post_path(@post, from: ("admin" if admin_post_view?)), notice: "Изменения сохранены"
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    authorize! :destroy, @post
    @post.destroy!

    redirect_to admin_post_view? ? admin_posts_path : mine_posts_path,
                status: :see_other
  end

  private

  def set_available_events
    @available_events = Event.order(:date)
  end

  def set_collections
    current_user.saved_collection
    @collections = current_user.collections.order(:created_at)
  end

  def set_post
    @post = Post.find(params[:id])
  end

  def post_params
    params.require(:post).permit(
      :title,
      :body,
      :image,
      category_list: [],
      event_ids: []
    )
  end

  def posts_layout
    if admin_post_view? && !%w[index mine].include?(action_name)
      "admin"
    else
      "application"
    end
  end
end
