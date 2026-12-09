class Collection < ApplicationRecord
  belongs_to :user

  has_many :collection_items, dependent: :destroy

  has_many :posts, through: :collection_items,
                  source: :collectable,
                  source_type: "Post"

  has_many :events, through: :collection_items,
                    source: :collectable,
                    source_type: "Event"

  validates :title, presence: true

  validates :collection_type,
            inclusion: { in: %w[saved custom] }

  validates :collection_type,
            uniqueness: { scope: :user_id },
            if: :saved?

  def saved?
    collection_type == "saved"
  end
end
