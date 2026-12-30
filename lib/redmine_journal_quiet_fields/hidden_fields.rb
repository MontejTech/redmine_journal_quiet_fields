# frozen_string_literal: true

module RedmineJournalQuietFields
  # Ids of the custom fields named in the plugin settings (names, case-insensitive, or ids; separated by comma / new line).
  module HiddenFields
    module_function

    def tokens
      raw = (Setting.plugin_redmine_journal_quiet_fields || {})['hidden_fields'].to_s
      raw.split(/[,\n]/).map(&:strip).reject(&:empty?)
    end

    def ids
      t = tokens
      return [] if t.empty?

      numeric, names = t.partition { |x| x =~ /\A\d+\z/ }
      ids = numeric.map(&:to_i)
      unless names.empty?
        wanted = names.map(&:downcase)
        ids += CustomField.pluck(:id, :name).select { |_, n| wanted.include?(n.to_s.strip.downcase) }.map(&:first)
      end
      ids.uniq
    end

    def names
      i = ids
      i.empty? ? [] : CustomField.where(id: i).pluck(:name)
    end

    def hidden?(custom_field_id)
      ids.include?(custom_field_id.to_i)
    end
  end
end
