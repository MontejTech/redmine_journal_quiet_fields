# Redmine Journal Quiet Fields

A Redmine plugin that keeps chosen **custom fields out of an issue's history, its update e-mails and the "(diff)" view** - while still saving their values.

Useful when a custom field is maintained by scripts, integrations or imports and its content is noise (or sensitive) for people following the issue. Typical examples:

- a JSON blob or calculated snapshot (cost, pricing, sync state) written by an automation,
- an external system's ID or checksum updated on every sync,
- internal scoring / metadata that should be stored but not announced to watchers.

Without the plugin, every change to such a field adds a journal entry and sends a notification e-mail to everyone watching the issue.

## Features

- Choose the fields by **name or ID** in the plugin settings.
- The value is **still saved** on the issue (and available via UI and REST API).
- A save that changes **only hidden fields writes no journal and sends no e-mail**.
- A save that changes hidden and visible fields journals only the visible ones.
- Entries written **before** the field was hidden are hidden too: issue history, e-mails, REST API journals, and the "(diff)" link (returns *Unauthorized*).

### What it does not do

The field itself stays visible on the issue form, issue page and API. To hide the field from users entirely, use the custom field's own **role visibility** setting in Redmine (note that roles without visibility cannot then write the field either).

## Compatibility

| Redmine | Status |
|---|---|
| 6.0+ | Supported (developed and tested on 6.1.6) |
| 5.x and older | Not supported |

No database migrations; no extra gems.

## Installation

```bash
cd <redmine>/plugins
git clone https://github.com/MontejTech/redmine_journal_quiet_fields.git redmine_journal_quiet_fields
# the folder name must be exactly redmine_journal_quiet_fields
```

Then restart Redmine (Puma/Passenger/etc.). There is nothing to migrate.

### Docker

Mount or copy the plugin into the container's plugins directory and restart it:

```bash
docker run -d --name redmine -p 3000:3000 \
  -v "$PWD/redmine_journal_quiet_fields:/usr/src/redmine/plugins/redmine_journal_quiet_fields" \
  redmine:6
```

For an existing deployment, add the same volume (or a `COPY` line in your Dockerfile) and recreate the container.

### Uninstall

Delete the plugin folder and restart Redmine. Journal data is untouched; previously hidden entries become visible again.

## Configuration

**Administration → Plugins → Redmine Journal Quiet Fields → Configure**

Enter one custom field **name** (case-insensitive) or **ID** per line (commas also work). The default is `Cost Snapshot` - change it to your own field(s).

```
Cost Snapshot
Sync Checksum
42
```

Changes apply immediately; no restart is needed.

## How it works

- `Journal#add_custom_field_detail` is overridden so changes to hidden fields are never recorded. Redmine does not save a journal that has no notes and no details, so no e-mail is sent.
- `Journal#visible_details` filters out already-stored details of hidden fields (history, notifications, API).
- `JournalsController#diff` is guarded so the diff link cannot reveal a hidden value.

## Tests

Run from the Redmine root:

```bash
bin/rails test plugins/redmine_journal_quiet_fields/test
```

Tested on Redmine 6.1.6 (`redmine:6` Docker image, SQLite). The diff-link guard is not covered by an automated test.

## Contributing

Issues and pull requests are welcome. Please include a test for behaviour changes and keep Redmine 6.0+ compatibility.

## License

MIT - see [LICENSE](LICENSE). © 2026 Dipak Mali - Montej Tech LLP.
