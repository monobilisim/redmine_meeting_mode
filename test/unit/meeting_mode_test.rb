# frozen_string_literal: true

require File.expand_path('../../../../test/test_helper', __dir__)

class MeetingModeUnitTest < ActiveSupport::TestCase
  fixtures :projects, :users, :email_addresses, :user_preferences, :members, :member_roles, :roles,
           :trackers, :projects_trackers, :enabled_modules, :issue_statuses, :enumerations,
           :issues, :journals

  def setup
    @user = User.find(2)
    @journal = Journal.create!(journalized: Issue.find(2), notes: 'Secret', private_notes: true, user_id: 1)
  end

  def teardown
    RedmineMeetingMode::Current.reset
  end

  def test_inactive_outside_web_request_even_if_enabled
    @user.pref[RedmineMeetingMode::PREF_KEY] = '1'
    @user.pref.save!
    assert RedmineMeetingMode.enabled_for?(@user)
    assert_not RedmineMeetingMode.active_for?(@user)
    assert @user.allowed_to?(:view_private_notes, Project.find(1))
    assert_includes Journal.visible(@user).to_a, @journal
  end

  def test_active_only_for_the_request_user
    RedmineMeetingMode::Current.user_id = @user.id
    assert_not @user.allowed_to?(:view_private_notes, Project.find(1))
    assert @user.allowed_to?(:view_issues, Project.find(1))
    assert_not_includes Journal.visible(@user).to_a, @journal
    assert_not_includes Issue.find(2).visible_journals_with_index(@user), @journal

    admin = User.find(1)
    assert admin.allowed_to?(:view_private_notes, Project.find(1))
    assert_includes Journal.visible(admin).to_a, @journal
  end

  def test_other_users_are_not_affected
    RedmineMeetingMode::Current.user_id = 1
    assert @user.allowed_to?(:view_private_notes, Project.find(1))
  end
end
