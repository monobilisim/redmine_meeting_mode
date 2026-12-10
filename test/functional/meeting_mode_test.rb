# frozen_string_literal: true

require File.expand_path('../../../../test/test_helper', __dir__)

class MeetingModeToggleTest < Redmine::ControllerTest
  tests MeetingModeController

  fixtures :users, :email_addresses, :user_preferences

  def test_toggle_requires_login
    post :toggle
    assert_response :redirect
    assert_match %r{/login}, response.location
  end

  def test_toggle_switches_preference_on_and_off
    @request.session[:user_id] = 2
    @request.env['HTTP_REFERER'] = 'http://test.host/issues/1'

    post :toggle
    assert_redirected_to 'http://test.host/issues/1'
    assert RedmineMeetingMode.enabled_for?(User.find(2))

    post :toggle
    assert_not RedmineMeetingMode.enabled_for?(User.find(2))
  end
end

class MeetingModeIssuesTest < Redmine::ControllerTest
  tests IssuesController

  fixtures :projects, :users, :email_addresses, :user_preferences, :members, :member_roles, :roles,
           :trackers, :projects_trackers, :enabled_modules, :issue_statuses, :issue_categories,
           :enumerations, :issues, :journals, :journal_details, :workflows, :versions

  def setup
    @others_private = Journal.create!(journalized: Issue.find(2), notes: 'Secret from admin',
                                      private_notes: true, user_id: 1)
    @own_private = Journal.create!(journalized: Issue.find(2), notes: 'Secret from jsmith',
                                   private_notes: true, user_id: 2)
    @public = Journal.create!(journalized: Issue.find(2), notes: 'Public note', user_id: 1)
    @request.session[:user_id] = 2
  end

  def test_private_notes_are_shown_when_meeting_mode_is_off
    get :show, params: {id: 2}
    assert_response :success
    assert_select "#change-#{@others_private.id}", 1
    assert_select "#change-#{@own_private.id}", 1
    assert_select "#change-#{@public.id}", 1
    assert_select 'a.meeting-mode-toggle svg use[href*="plugin_assets/redmine_meeting_mode/icons"][href$="#icon--screen-share"]'
    assert_select 'head link[rel=stylesheet][href*="plugin_assets/redmine_meeting_mode/meeting_mode"]'
  end

  def test_meeting_mode_hides_all_private_notes_including_own
    enable_meeting_mode(2)
    get :show, params: {id: 2}
    assert_response :success
    assert_select "#change-#{@others_private.id}", 0
    assert_select "#change-#{@own_private.id}", 0
    assert_select "#change-#{@public.id}", 1
    assert_select 'a.meeting-mode-toggle', text: /✓/
  end

  def test_meeting_mode_hides_private_notes_for_admin
    enable_meeting_mode(1)
    @request.session[:user_id] = 1
    get :show, params: {id: 2}
    assert_response :success
    assert_select "#change-#{@others_private.id}", 0
    assert_select "#change-#{@public.id}", 1
  end

  def test_meeting_mode_hides_private_notes_in_last_notes_column
    enable_meeting_mode(2)
    get :index, params: {set_filter: 1, issue_id: '2', c: %w(subject last_notes)}
    assert_response :success
    assert_select 'td.last_notes', text: /Public note/
    assert_select 'body', text: /Secret from/, count: 0
  end

  def test_meeting_mode_does_not_apply_to_api_requests
    enable_meeting_mode(2)
    @request.session[:user_id] = nil
    with_settings rest_api_enabled: '1' do
      get :show, params: {id: 2, format: 'json', include: 'journals', key: User.find(2).api_key}
    end
    assert_response :success
    ids = response.parsed_body['issue']['journals'].pluck('id')
    assert_includes ids, @others_private.id
    assert_includes ids, @own_private.id
  end

  private

  def enable_meeting_mode(user_id)
    user = User.find(user_id)
    user.pref[RedmineMeetingMode::PREF_KEY] = '1'
    user.pref.save!
  end
end

class MeetingModeSearchTest < Redmine::ControllerTest
  tests SearchController

  fixtures :projects, :users, :email_addresses, :user_preferences, :members, :member_roles, :roles,
           :trackers, :projects_trackers, :enabled_modules, :issue_statuses, :enumerations,
           :issues, :journals

  def test_meeting_mode_hides_private_notes_from_search
    Journal.create!(journalized: Issue.find(2), notes: 'zebrasecretword', private_notes: true, user_id: 1)
    @request.session[:user_id] = 2

    get :index, params: {q: 'zebrasecretword', issues: 1}
    assert_select '#search-results dt', 1

    user = User.find(2)
    user.pref[RedmineMeetingMode::PREF_KEY] = '1'
    user.pref.save!
    get :index, params: {q: 'zebrasecretword', issues: 1}
    assert_select '#search-results dt', 0
  end
end
