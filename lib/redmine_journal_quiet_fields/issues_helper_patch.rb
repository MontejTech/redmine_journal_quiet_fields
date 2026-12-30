# frozen_string_literal: true

module RedmineJournalQuietFields
  # The field list at the bottom of every issue e-mail (text and html) leaves the hidden fields out too.
  module IssuesHelperPatch
    def email_issue_attributes(issue, user, html)
      items = super
      names = HiddenFields.names
      return items if names.empty?

      items.reject do |item|
        s = item.to_s
        names.any? do |n|
          html ? s.start_with?("<strong>#{ERB::Util.h(n)}: </strong>") : s.start_with?("#{n}: ")
        end
      end
    end
  end
end
