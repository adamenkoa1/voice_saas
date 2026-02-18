# frozen_string_literal: true

class TeamMember < ApplicationRecord
  # Associations
  belongs_to :user
  belongs_to :member, class_name: "User"

  # Enums
  enum :role, { admin: 0, member: 1, viewer: 2 }, prefix: true

  # Validations
  validates :member_id, uniqueness: { scope: :user_id, message: "is already a team member" }
  validates :role, presence: true
  validate :cannot_add_self
  validate :team_tier_required
  validate :team_limit_not_exceeded, on: :create

  # Scopes
  scope :active, -> { where(active: true) }
  scope :inactive, -> { where(active: false) }
  scope :pending_invitation, -> {
    where.not(invitation_token: nil)
         .where(invitation_accepted_at: nil)
  }
  scope :admins, -> { role_admin }
  scope :ordered, -> { order(:created_at) }

  # Callbacks
  before_create :generate_invitation_token, if: -> { invited_email.present? }
  before_create :set_default_permissions_from_role

  # Default permissions by role
  ROLE_PERMISSIONS = {
    admin: {
      can_create_invoices: true,
      can_create_quotes: true,
      can_manage_clients: true,
      can_view_reports: true,
      can_manage_team: true
    },
    member: {
      can_create_invoices: true,
      can_create_quotes: true,
      can_manage_clients: true,
      can_view_reports: false,
      can_manage_team: false
    },
    viewer: {
      can_create_invoices: false,
      can_create_quotes: false,
      can_manage_clients: false,
      can_view_reports: true,
      can_manage_team: false
    }
  }.freeze

  # Instance methods
  def accept_invitation!(accepting_user)
    return false unless invitation_token.present? && invitation_accepted_at.nil?

    update!(
      member: accepting_user,
      invitation_accepted_at: Time.current,
      invitation_token: nil
    )
  end

  def deactivate!
    update!(active: false, deactivated_at: Time.current)
  end

  def reactivate!
    update!(active: true, deactivated_at: nil)
  end

  def can?(permission)
    return true if role_admin?

    permissions[permission.to_s] == true
  end

  def pending_invitation?
    invitation_token.present? && invitation_accepted_at.nil?
  end

  def set_default_permissions!
    update!(permissions: ROLE_PERMISSIONS[role.to_sym] || {})
  end

  def resend_invitation!
    return false unless pending_invitation?

    generate_invitation_token
    save!
    # TODO: Send invitation email
    true
  end

  class << self
    def default_permissions_for(role)
      ROLE_PERMISSIONS[role.to_sym] || {}
    end
  end

  private

  def generate_invitation_token
    self.invitation_token = SecureRandom.urlsafe_base64(32)
    self.invitation_sent_at = Time.current
  end

  def set_default_permissions_from_role
    self.permissions = ROLE_PERMISSIONS[role.to_sym] || {} if permissions.blank?
  end

  def cannot_add_self
    return unless user_id == member_id

    errors.add(:member, "cannot be yourself")
  end

  def team_tier_required
    return if user.blank?
    return if user.subscription_tier_pro? || user.subscription_tier_team?

    errors.add(:base, "Team features require Pro or Team subscription")
  end

  def team_limit_not_exceeded
    return if user.blank?
    return if user.can_add_team_member?

    errors.add(:base, "Team member limit reached for your subscription tier")
  end
end
