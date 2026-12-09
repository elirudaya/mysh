class Event < ApplicationRecord
  belongs_to :user

  has_many :post_events, dependent: :destroy
  has_many :posts, through: :post_events

  has_many :collection_items, as: :collectable, dependent: :destroy
  has_many :collections, through: :collection_items

  has_one_attached :image

  validates :title, :description, :date, :city, presence: true
  validate :image_format

  scope :future, -> {
    where("date >= ?", Time.current.beginning_of_day)
  }

  scope :upcoming, -> {
    today = Time.current

    where(date: today.beginning_of_day..(today + 14.days).end_of_day)
  }

  scope :past, -> {
    where("date < ?", Time.current.beginning_of_day)
  }

  scope :in_city, ->(city) { where(city: city) }

  def status_label
    today = Date.current
    event_date = date.to_date
    days = (event_date - today).to_i

    if days < 0
      "Прошло"
    elsif days == 0
      "Сегодня"
    elsif days == 1
      "Завтра"
    elsif event_date == today.next_month
      "Через месяц"
    elsif days % 100 >= 11 && days % 100 <= 14
      "Через #{days} дней"
    elsif days % 10 == 1
      "Через #{days} день"
    elsif [ 2, 3, 4 ].include?(days % 10)
      "Через #{days} дня"
    else
      "Через #{days} дней"
    end
  end
  private

  def image_format
    return unless image.attached?

    unless image.blob.content_type.in?(%w[image/jpeg image/png image/webp])
      errors.add(:image, "должна быть в формате JPG, PNG или WebP")
    end
  end
end
