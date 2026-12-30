require_relative '../test_helper'

class QuietFieldsMailTest < ActiveSupport::TestCase
  fixtures :projects, :users, :email_addresses, :roles, :members, :member_roles, :issues, :issue_statuses, :trackers, :projects_trackers,
           :enabled_modules, :custom_fields, :custom_values, :custom_fields_trackers, :custom_fields_projects, :journals, :journal_details,
           :enumerations, :workflows, :watchers

  setup do
    @snap = IssueCustomField.create!(name: 'Cost Snapshot', field_format: 'text', is_for_all: true, tracker_ids: Tracker.pluck(:id))
    @price = IssueCustomField.create!(name: 'Price', field_format: 'float', is_for_all: true, tracker_ids: Tracker.pluck(:id))
    Setting.plugin_redmine_journal_quiet_fields = { 'hidden_fields' => 'Cost Snapshot' }
    Setting.notified_events = Redmine::Notifiable.all.map(&:name)
    ActionMailer::Base.deliveries.clear
    @issue = Issue.find(1)                       # author = user 2 (jsmith)
    @issue.update_columns(assigned_to_id: 3)
    User.find(2).update!(mail_notification: 'all')
    User.find(3).update!(mail_notification: 'all')
    User.current = User.find(1)
  end

  def save(values, notes = '')
    @issue.reload
    @issue.init_journal(User.current, notes)
    @issue.custom_field_values = values
    @issue.save!
    perform_enqueued_jobs rescue nil
    ActionMailer::Base.deliveries.dup
  end

  test 'margin save (price + hidden snapshot + note) still mails the assignee and the author' do
    mails = nil
    perform_enqueued = -> { ActiveJob::Base.queue_adapter.respond_to?(:perform_enqueued_jobs=) }
    ActiveJob::Base.queue_adapter.perform_enqueued_jobs = true if perform_enqueued.call
    mails = save({ @snap.id.to_s => '{"x":1}', @price.id.to_s => '12.5' }, 'Margins updated: BD 0 % -> 5 %.')
    to = mails.flat_map(&:to)
    assert_includes to, User.find(3).mail
    assert_includes to, User.find(2).mail
    body = mails.map { |m| m.text_part ? m.text_part.body.to_s : m.body.to_s }.join
    refute_includes body, 'Cost Snapshot'
    assert_includes body, 'Price'
  end

  test 'snapshot-only save sends nothing' do
    ActiveJob::Base.queue_adapter.perform_enqueued_jobs = true if ActiveJob::Base.queue_adapter.respond_to?(:perform_enqueued_jobs=)
    assert_empty save(@snap.id.to_s => '{"y":2}')
  end

  test 'status change by a user still mails' do
    ActiveJob::Base.queue_adapter.perform_enqueued_jobs = true if ActiveJob::Base.queue_adapter.respond_to?(:perform_enqueued_jobs=)
    @issue.reload; @issue.init_journal(User.current, ''); @issue.status = IssueStatus.find(2); @issue.save!
    assert_not_empty ActionMailer::Base.deliveries
  end
end

class QuietFieldsMailScopeTest < ActiveSupport::TestCase
  fixtures :projects, :users, :email_addresses, :roles, :members, :member_roles, :issues, :issue_statuses, :trackers, :projects_trackers,
           :enabled_modules, :custom_fields, :custom_values, :custom_fields_trackers, :custom_fields_projects, :enumerations, :workflows

  test 'issue fields leave the hidden field out only while a mail is built' do
    cf = IssueCustomField.create!(name: 'Cost Snapshot', field_format: 'text', is_for_all: true, tracker_ids: Tracker.pluck(:id))
    Setting.plugin_redmine_journal_quiet_fields = { 'hidden_fields' => 'Cost Snapshot' }
    issue = Issue.find(1); u = User.find(1)
    assert_includes issue.visible_custom_field_values(u).map(&:custom_field_id), cf.id
    Thread.current[:rjqf_mail] = true
    refute_includes issue.visible_custom_field_values(u).map(&:custom_field_id), cf.id
  ensure
    Thread.current[:rjqf_mail] = nil
  end

  test 'the flag is cleared after a mail and the web view is unaffected' do
    cf = IssueCustomField.create!(name: 'Cost Snapshot', field_format: 'text', is_for_all: true, tracker_ids: Tracker.pluck(:id))
    Setting.plugin_redmine_journal_quiet_fields = { 'hidden_fields' => 'Cost Snapshot' }
    issue = Issue.find(1)
    Mailer.deliver_issue_add(issue) rescue nil
    assert_nil Thread.current[:rjqf_mail]
    assert_includes issue.visible_custom_field_values(User.find(1)).map(&:custom_field_id), cf.id
  end
end
