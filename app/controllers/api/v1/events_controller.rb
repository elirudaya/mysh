class Api::V1::EventsController < ApplicationController
  def index
    @events = Event.future.order(:date)
  end

  def upcoming
    @events = Event.upcoming.order(:date)

    render :index
  end

  def past
    @events = Event.past.order(date: :desc)

    render :index
  end
end
