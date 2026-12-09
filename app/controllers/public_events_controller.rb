class PublicEventsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_event, only: [ :show, :edit, :update, :destroy ]
  before_action :set_collections, only: [ :index, :show ]

  def index
    @my_events = params[:tab] == "mine"

    periods = @my_events ? %w[all past] : %w[all upcoming past]
    @period = params[:period].presence_in(periods) || "all"

    events = @my_events ? current_user.events : Event

    case @period
    when "upcoming"
      @events = events.upcoming.order(:date)
    when "past"
      @events = events.past.order(date: :desc)
    else
      @events = events.future.order(:date)
    end
  end

  def show
    authorize! :read, @event
  end

  def new
    @event = Event.new
    authorize! :create, @event
  end

  def create
    @event = current_user.events.new(event_params)
    authorize! :create, @event

    if @event.save
      redirect_to event_path(@event), notice: "Мероприятие создано"
    else
      render :new, status: :unprocessable_content
    end
  end

  def edit
    authorize! :update, @event
  end

  def update
    authorize! :update, @event

    if @event.update(event_params)
      redirect_to event_path(@event), notice: "Мероприятие обновлено"
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    authorize! :destroy, @event
    @event.destroy!

    redirect_to events_path, status: :see_other
  end

  private

  def set_event
    @event = Event.find(params[:id])
  end

  def set_collections
    current_user.saved_collection
    @collections = current_user.collections.order(:created_at)
  end

  def event_params
    params.require(:event).permit(
      :title,
      :description,
      :date,
      :city,
      :address,
      :capacity,
      :image
    )
  end
end
