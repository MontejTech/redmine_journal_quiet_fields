# Redmine Journal Quiet Fields

Keeps chosen custom fields out of an issue's **history**, the **update e-mails** and the **"(diff)" view**.
Written for a JSON "Cost Snapshot" long-text field that scripts keep in sync; it must be saved but never shown to watchers.

- Setting (Administration > Plugins > Configure): custom field **names or ids**, one per line. Default `Cost Snapshot`.
- The value is still saved on the issue; only the journal detail is left out.
- A save that changes nothing but hidden fields writes **no journal and sends no e-mail**.
- Entries written earlier are hidden too (history, e-mails, API journals, diff link).
- Not hidden: the field itself on the issue / API. To hide it from users altogether use the field's role visibility (writers then cannot save it).

## Install
Copy the folder to `<redmine>/plugins/redmine_journal_quiet_fields`, restart Redmine (no migrations).

## Tests (Redmine 6.1.6, `redmine:6` Docker image, sqlite; `mocha/minitest` stubbed on RUBYLIB)
`bin/rails test plugins/redmine_journal_quiet_fields/test` - 4 tests green. The diff-link guard is not covered by a test.
