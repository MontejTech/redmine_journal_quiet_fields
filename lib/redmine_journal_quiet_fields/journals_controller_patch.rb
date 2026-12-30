# frozen_string_literal: true

module RedmineJournalQuietFields
  module JournalsControllerPatch
    def self.prepended(base)
      base.before_action :refuse_hidden_field_diff, only: :diff
    end

    private

    # the "(diff)" link of an old entry must not show the value either
    def refuse_hidden_field_diff
      detail = @journal && @journal.details.find_by_id(params[:detail_id])
      raise ::Unauthorized if detail && detail.property == 'cf' && HiddenFields.hidden?(detail.prop_key)
    end
  end
end
