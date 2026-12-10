# frozen_string_literal: true

require_relative 'lib/redmine_meeting_mode'
require_relative 'lib/redmine_meeting_mode/patches'
require_relative 'lib/redmine_meeting_mode/hooks'

Redmine::Plugin.register :redmine_meeting_mode do
  name 'Redmine Meeting Mode'
  author 'Mono'
  description 'Per-user toggle that hides private notes from your own screen, e.g. while screen sharing with a customer.'
  version '0.1.0'
  requires_redmine version_or_higher: '6.0.0'

  menu :account_menu, :meeting_mode,
       {controller: 'meeting_mode', action: 'toggle'},
       caption: proc { RedmineMeetingMode.menu_caption },
       html: {method: 'post', class: 'meeting-mode-toggle'},
       icon: 'screen-share', plugin: :redmine_meeting_mode,
       if: proc { User.current.logged? },
       before: :my_account
end

# Redmine 6+ already runs plugin init.rb files inside a to_prepare block,
# so the patches are applied directly here.
RedmineMeetingMode::Patches.apply
