class User < ApplicationRecord
  devise :database_authenticatable,
         #  :registerable,
         :recoverable,
         :rememberable,
         :validatable

  has_one :profile, dependent: :destroy
  after_create :create_user_profile
  after_create :create_invites

  has_many :posts, dependent: :destroy
  has_many :comments, dependent: :destroy
  has_many :events, dependent: :destroy

  has_many :collections, dependent: :destroy
  has_many :collection_items, through: :collections

  has_one :invite,
        class_name: "Invite",
        foreign_key: "invitee_id",
        dependent: :nullify

  has_many :invites,
          class_name: "Invite",
          foreign_key: "inviter_id",
          dependent: :destroy

  def saved_collection
    collections.find_or_create_by!(collection_type: "saved") do |collection|
      collection.title = "Сохраненные"
    end
  end

  private

  def create_user_profile
    create_profile!
  end

  def create_invites
    5.times do
      invites.create!
    end
  end
end
