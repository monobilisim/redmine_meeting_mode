# frozen_string_literal: true

module RedmineMeetingMode
  class Hooks < Redmine::Hook::ViewListener
    def view_layouts_base_html_head(context={})
      stylesheet_link_tag('meeting_mode', plugin: 'redmine_meeting_mode')
    end
  end
end
