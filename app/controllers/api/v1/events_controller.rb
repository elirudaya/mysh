class Api::V1::EventsController < ApplicationController
  def index
    @events = Event.order(:date)
  end

  def upcoming
    @events = Event.upcoming.order(:date)

    render :index
  end
end
