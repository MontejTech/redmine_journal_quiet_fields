# frozen_string_literal: true

require File.expand_path('lib/redmine_journal_quiet_fields/hidden_fields', __dir__)
require File.expand_path('lib/redmine_journal_quiet_fields/journal_patch', __dir__)
require File.expand_path('lib/redmine_journal_quiet_fields/journals_controller_patch', __dir__)
require File.expand_path('lib/redmine_journal_quiet_fields/issues_helper_patch', __dir__)
require File.expand_path('lib/redmine_journal_quiet_fields/issue_patch', __dir__)
require File.expand_path('lib/redmine_journal_quiet_fields/mailer_scope', __dir__)

Redmine::Plugin.register :redmine_journal_quiet_fields do
  name 'Redmine Journal Quiet Fields'
  author 'Dipak Mali - Montej Tech LLP'
  description 'Keeps chosen custom fields (e.g. a JSON "Cost Snapshot") out of issue history, update e-mails and the diff view'
  version '0.1.0'
  requires_redmine version_or_higher: '6.0.0'
  settings default: { 'hidden_fields' => 'Cost Snapshot' }, partial: 'settings/redmine_journal_quiet_fields'
end

# Redmine 6 runs init.rb inside to_prepare, so the patches are applied directly (see redmine_import_upsert).
Journal.prepend RedmineJournalQuietFields::JournalPatch unless Journal.included_modules.include?(RedmineJournalQuietFields::JournalPatch)
unless JournalsController.included_modules.include?(RedmineJournalQuietFields::JournalsControllerPatch)
  JournalsController.prepend RedmineJournalQuietFields::JournalsControllerPatch
end
unless IssuesHelper.included_modules.include?(RedmineJournalQuietFields::IssuesHelperPatch)
  IssuesHelper.prepend RedmineJournalQuietFields::IssuesHelperPatch
end
Issue.prepend RedmineJournalQuietFields::IssuePatch unless Issue.included_modules.include?(RedmineJournalQuietFields::IssuePatch)
Mailer.include RedmineJournalQuietFields::MailerScope unless Mailer.included_modules.include?(RedmineJournalQuietFields::MailerScope)
