# frozen_string_literal: true

module RedmineJournalQuietFields
  module JournalPatch
    # New changes of a hidden field are not written to the history at all. A journal left with neither notes nor details
    # is not saved by Redmine, so nothing is shown and no e-mail is sent for it.
    def add_custom_field_detail(custom_field_id, old_value, value)
      return nil if HiddenFields.hidden?(custom_field_id)

      super
    end

    # Entries written before the field was hidden are not shown either (history, e-mails, API).
    def visible_details(*args)
      hidden = HiddenFields.ids
      list = super
      return list if hidden.empty?

      list.reject { |d| d.property == 'cf' && hidden.include?(d.prop_key.to_i) }
    end
  end
end
