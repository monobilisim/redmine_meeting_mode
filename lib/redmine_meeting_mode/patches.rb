# frozen_string_literal: true

module RedmineMeetingMode
  # Redmine hides private notes from users without the "View private notes"
  # permission in a few places; each patch below forces that same path when
  # meeting mode is active. Unlike the core rules, the user's own private notes
  # are hidden too.
  module Patches
    module ApplicationControllerPatch
      private

      def user_setup
        super
        RedmineMeetingMode::Current.user_id =
          if !api_request? && RedmineMeetingMode.enabled_for?(User.current)
            User.current.id
          end
      end
    end

    # Covers the issue page history, its PDF export and the update conflict view.
    module UserPatch
      def allowed_to?(action, context, options={}, &)
        return false if action == :view_private_notes && RedmineMeetingMode.active_for?(self)

        super
      end
    end

    # Issue page history and PDF: core keeps the user's own private notes.
    module IssuePatch
      def visible_journals_with_index(user=User.current)
        result = super
        result.reject!(&:private_notes?) if RedmineMeetingMode.active_for?(user)
        result
      end
    end

    # Journal.visible (quote, edit, diff), activity, issue list "Last notes"
    # column, notes filters and Atom feeds.
    module JournalClassPatch
      def visible_notes_condition(user=User.current, options={})
        if RedmineMeetingMode.active_for?(user)
          sanitize_sql_for_conditions(["#{table_name}.private_notes = ?", false])
        else
          super
        end
      end
    end

    # Search results.
    module ProjectClassPatch
      def allowed_to_condition(user, permission, options={})
        if permission == :view_private_notes && RedmineMeetingMode.active_for?(user)
          '1=0'
        else
          super
        end
      end
    end

    def self.apply
      prepend_once(ApplicationController, ApplicationControllerPatch)
      prepend_once(User, UserPatch)
      prepend_once(Issue, IssuePatch)
      prepend_once(Journal.singleton_class, JournalClassPatch)
      prepend_once(Project.singleton_class, ProjectClassPatch)
    end

    def self.prepend_once(target, patch)
      target.prepend(patch) unless target.ancestors.include?(patch)
    end
  end
end
