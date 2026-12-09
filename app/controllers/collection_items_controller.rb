class CollectionItemsController < ApplicationController
  before_action :authenticate_user!

  def create
    collection = current_user.collections.find(params[:collection_id])
    authorize! :manage, collection

    collectable = case params[:collectable_type]
    when "Post"
      Post.find(params[:collectable_id])
    when "Event"
      Event.find(params[:collectable_id])
    else
      raise ActiveRecord::RecordNotFound
    end

    authorize! :read, collectable if collectable.is_a?(Post)

    collection.collection_items.find_or_create_by!(
      collectable: collectable
    )

    redirect_to return_path(collectable, collection),
                notice: "Добавлено в коллекцию",
                status: :see_other
  end

  def destroy
    item = current_user.collection_items.find(params[:id])

    collection = item.collection
    collectable = item.collectable

    authorize! :manage, collection

    item.destroy!

    redirect_to return_path(collectable, collection),
                notice: "Удалено из коллекции",
                status: :see_other
  end

  private

  def return_path(collectable, collection)
    case params[:from]
    when "feed"
      posts_path(category: params[:category])
    when "events"
      events_path(period: params[:period])
    when "admin_post"
      if current_user.admin? && collectable.is_a?(Post)
        post_path(collectable, from: "admin")
      else
        polymorphic_path(collectable)
      end
    when "collection"
      collection_path(collection)
    else
      polymorphic_path(collectable)
    end
  end
end
