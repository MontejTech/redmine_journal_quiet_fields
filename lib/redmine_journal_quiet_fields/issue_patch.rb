# frozen_string_literal: true

module RedmineJournalQuietFields
  # While a mail is being built, Issue#visible_custom_field_values leaves the hidden fields out. This covers every template
  # (core or from another plugin) that lists the issue's fields through that method, not only the core helper.
  module IssuePatch
    def visible_custom_field_values(*args)
      list = super
      return list unless Thread.current[:rjqf_mail]

      hidden = HiddenFields.ids
      hidden.empty? ? list : list.reject { |v| hidden.include?(v.custom_field_id.to_i) }
    end
  end
end
