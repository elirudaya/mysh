require "securerandom"

class InvitesController < ApplicationController
  before_action :authenticate_user!, only: [ :update ]
  before_action :require_guest, only: [ :use, :create_user ]
  before_action :set_pending_invite, only: [ :use, :create_user ]

  def update
    @invite = current_user.invites.left.find(params[:id])

    email = params[:invite][:email].to_s.strip.downcase

    if email.blank? || User.exists?(email: email)
      redirect_to profile_path(current_user.profile),
                  alert: "Укажи почту нового пользователя",
                  status: :see_other
      return
    end

    @invite.with_lock do
      raise ActiveRecord::RecordNotFound unless @invite.email.nil?

      @invite.update!(
        email: email,
        token: SecureRandom.urlsafe_base64(32)
      )
    end

    InviteMailer.with(
      email: @invite.email,
      token: @invite.token
    ).send_link.deliver_now

    redirect_to profile_path(current_user.profile),
                notice: "Приглашение создано",
                status: :see_other

  rescue ActiveRecord::RecordInvalid => error
    redirect_to profile_path(current_user.profile),
                alert: error.record.errors.full_messages.to_sentence,
                status: :see_other
  end

  def use
    @user = User.new(email: @invite.email)
  end

  def create_user
    @user = User.new(
      email: @invite.email,
      password: params[:password],
      password_confirmation: params[:password_confirmation].to_s
    )

    @invite.with_lock do
      unless @invite.token.present? &&
             @invite.token == params[:token] &&
             @invite.invitee_id.nil?

        raise ActiveRecord::RecordNotFound
      end

      @user.save!

      @invite.update!(
        invitee: @user,
        token: nil
      )
    end

    redirect_to new_user_session_path,
                notice: "Аккаунт создан. Теперь можно войти.",
                status: :see_other

  rescue ActiveRecord::RecordInvalid => error
    flash.now[:alert] = error.record.errors.full_messages.to_sentence
    render :use, status: :unprocessable_content
  end

  private

  def set_pending_invite
    raise ActiveRecord::RecordNotFound if params[:token].blank?

    @invite = Invite.pending.find_by!(token: params[:token])
  end

  def require_guest
    if user_signed_in?
      redirect_to profile_path(current_user.profile),
                  alert: "Выйди из аккаунта, чтобы принять приглашение"
    end
  end
end
