# frozen_string_literal: true

class MeetingModeController < ApplicationController
  before_action :require_login

  def toggle
    user = User.current
    enable = !RedmineMeetingMode.enabled_for?(user)
    user.pref[RedmineMeetingMode::PREF_KEY] = enable ? '1' : '0'
    user.pref.save
    flash[:notice] = l(enable ? :notice_meeting_mode_enabled : :notice_meeting_mode_disabled)
    redirect_back_or_default home_path, referer: true
  end
end
