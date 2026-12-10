# Redmine Meeting Mode

A per-user switch that hides **private notes** from your own screen, for example while
sharing your screen with a customer in a meeting.

## Usage

Click **Meeting mode** in the top-right account menu, just before "My account".
While it is on, the menu item shows **✓ Meeting mode**. Click it again to turn it off.

The setting is saved in your user preferences, so it stays on across pages, browser tabs and
new logins until you switch it off.

## What is hidden

While meeting mode is on, every private note is hidden from you, as if your role lacked the
"View private notes" permission. Your own private notes and those of admins are hidden too:

- issue history (all tabs) and issue PDF export
- issue list "Last notes" column and notes filters
- activity, search results and Atom feeds
- quoting or viewing a single journal

Field changes recorded in the same update as a private note stay visible, just as for
users without the permission.

## What is not affected

- Other users: meeting mode only changes what **you** see.
- REST API calls, even when made with your API key.
- Email notifications: you still receive private-note notifications.
- Private issues and other permissions: only private notes are hidden.

## Installation

The plugin directory must be named `redmine_meeting_mode` (with underscores), otherwise
Redmine fails to start with `Redmine::PluginNotFound`:

```
cd /opt/redmine/plugins
git clone https://github.com/monobilisim/redmine_meeting_mode.git
cd /opt/redmine
RAILS_ENV=production bin/rails assets:precompile   # menu icon
systemctl restart puma
```

No database migration is needed. Requires Redmine 6.0 or later.

## Tests

```
bin/rails test plugins/redmine_meeting_mode/test
```
