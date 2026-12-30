# frozen_string_literal: true

module RedmineJournalQuietFields
  module MailerScope
    def self.included(base)
      base.around_action :rjqf_mail_scope
    end

    private

    def rjqf_mail_scope
      Thread.current[:rjqf_mail] = true
      yield
    ensure
      Thread.current[:rjqf_mail] = nil
    end
  end
end
