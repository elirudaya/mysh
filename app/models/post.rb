class Post < ApplicationRecord
  belongs_to :user
  has_many :comments, dependent: :destroy

  has_many :post_events, dependent: :destroy
  has_many :events, through: :post_events

  has_many :collection_items, as: :collectable, dependent: :destroy
  has_many :collections, through: :collection_items

  has_one_attached :image

  acts_as_taggable_on :categories

  CATEGORIES = [
    "первые шаги",
    "личный опыт",
    "новая культура",
    "жизнь в городе",
    "документы",
    "транспорт",
    "жильё",
    "учёба",
    "работа",
    "мероприятия"
  ].freeze

  scope :approved, -> { where(status: "approved") }
  scope :recent, -> { order(created_at: :desc) }

  validates :title, presence: true
  validates :body, presence: true
  validates :status, inclusion: { in: %w[pending approved rejected] }

  validate :image_format
  validate :valid_categories

  private

  def valid_categories
    unless (category_list - CATEGORIES).empty?
      errors.add(:category_list, "содержит неизвестные категории")
    end
  end

  def image_format
    return unless image.attached?

    unless image.blob.content_type.in?(%w[image/jpeg image/png image/webp])
      errors.add(:image, "должна быть в формате JPG, PNG или WebP")
    end
  end
end
