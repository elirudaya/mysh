class Invite < ApplicationRecord
  belongs_to :inviter,
             class_name: "User",
             foreign_key: "inviter_id"

  belongs_to :invitee,
             class_name: "User",
             foreign_key: "invitee_id",
             optional: true

  scope :left, -> { where(email: nil) }
  scope :used, -> { where.not(email: nil) }

  scope :pending, -> {
    where(invitee_id: nil).where.not(token: nil)
  }

  validates :email,
            format: { with: Devise.email_regexp },
            allow_nil: true
end
