class PostEvent < ApplicationRecord
  belongs_to :post
  belongs_to :event

  validates :event_id, uniqueness: { scope: :post_id }
end
