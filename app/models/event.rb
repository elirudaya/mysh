class Event < ApplicationRecord
  belongs_to :user

  has_one_attached :image

  validates :title, :description, :date, :city, presence: true

  scope :upcoming, -> { where("date >= ?", Time.current) }
  scope :past, -> { where("date < ?", Time.current) }
  scope :in_city, ->(city) { where(city: city) }
end
