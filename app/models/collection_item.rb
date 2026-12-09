class CollectionItem < ApplicationRecord
  belongs_to :collection
  belongs_to :collectable, polymorphic: true

  validates :collectable_type, inclusion: { in: %w[Post Event] }

  validates :collectable_id,
            uniqueness: {
              scope: [ :collection_id, :collectable_type ]
            }
end
