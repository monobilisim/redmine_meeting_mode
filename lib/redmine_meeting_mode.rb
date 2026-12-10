# frozen_string_literal: true

module RedmineMeetingMode
  PREF_KEY = :meeting_mode

  # Set once per web request (see ApplicationControllerPatch) and reset
  # automatically by Rails between requests. Outside a web request
  # (API calls, mail delivery, background jobs) it stays nil, so meeting mode
  # never applies there.
  class Current < ActiveSupport::CurrentAttributes
    attribute :user_id
  end

  # Whether the user has switched meeting mode on (stored preference).
  def self.enabled_for?(user)
    user.present? && user.logged? && user.pref[PREF_KEY].to_s == '1'
  end

  # Whether private notes must be hidden from +user+ in the current request.
  def self.active_for?(user)
    user_id = Current.user_id
    user_id.present? && user.present? && user.id == user_id
  end

  def self.menu_caption
    key = enabled_for?(User.current) ? :label_meeting_mode_on : :label_meeting_mode
    ::I18n.t(key)
  end
end
