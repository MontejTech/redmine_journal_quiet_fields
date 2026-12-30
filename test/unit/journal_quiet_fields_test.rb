require_relative '../test_helper'

class JournalQuietFieldsTest < ActiveSupport::TestCase
  fixtures :projects, :users, :roles, :members, :member_roles, :issues, :issue_statuses, :trackers, :projects_trackers,
           :enabled_modules, :custom_fields, :custom_values, :custom_fields_trackers, :custom_fields_projects, :journals, :journal_details,
           :enumerations, :workflows

  setup do
    @cf = IssueCustomField.create!(name: 'Cost Snapshot', field_format: 'text', is_for_all: true, tracker_ids: Tracker.pluck(:id))
    @other = IssueCustomField.create!(name: 'Plain Field', field_format: 'string', is_for_all: true, tracker_ids: Tracker.pluck(:id))
    Setting.plugin_redmine_journal_quiet_fields = { 'hidden_fields' => 'cost snapshot' }
    @issue = Issue.find(1)
    User.current = User.find(2)
  end

  def update(values, notes = '')
    @issue.reload
    @issue.init_journal(User.current, notes)
    @issue.custom_field_values = values
    @issue.save!
    @issue.journals.order(:id).last
  end

  test 'hidden field change alone writes no journal' do
    before = Journal.count
    update(@cf.id.to_s => '{"a":1}')
    assert_equal before, Journal.count
    assert_equal '{"a":1}', @issue.reload.custom_field_value(@cf)
  end

  test 'hidden field is left out, other fields and notes are kept' do
    j = update({ @cf.id.to_s => '{"b":2}', @other.id.to_s => 'x' }, 'hello')
    keys = j.details.map { |d| d.prop_key.to_i }
    assert_includes keys, @other.id
    refute_includes keys, @cf.id
    assert_equal 'hello', j.notes
  end

  test 'old entries of a hidden field are not visible' do
    j = Journal.create!(journalized: @issue, user: User.current, notes: 'n')
    j.details << JournalDetail.new(property: 'cf', prop_key: @cf.id, old_value: 'a', value: 'b')
    assert_empty j.visible_details(User.find(1)).select { |d| d.prop_key.to_i == @cf.id }
  end

  test 'ids can be given as numbers' do
    Setting.plugin_redmine_journal_quiet_fields = { 'hidden_fields' => "#{@other.id}\n" }
    assert RedmineJournalQuietFields::HiddenFields.hidden?(@other.id)
    refute RedmineJournalQuietFields::HiddenFields.hidden?(@cf.id)
  end
end
