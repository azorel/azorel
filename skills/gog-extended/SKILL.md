---
name: gog-extended
description: Extended Google Workspace services via gog CLI. Use for Keep (notes), Contacts (CRM), Docs (documents), Slides (presentations), AppScript (automation), and Forms (surveys). All undocumented gog capabilities with practical use cases.
---

# Google Workspace Extended (gog-extended) Skill

The `gog` CLI (v0.11.0) provides access to **all** Google Workspace services. This skill documents the lesser-known services that complement our core stack (Gmail, Calendar, Tasks, Drive, Sheets).

## Quick Reference

| Service | CLI | Use Case | Status |
|---------|-----|----------|--------|
| Keep | `gog keep` | Quick notes, van to-dos, shopping reminders | ✅ Full support |
| Contacts | `gog contacts` | CRM, new person tracking, phone book | ✅ Full support |
| Docs | `gog docs` | Create/read meeting notes, reports, auto-generated docs | ✅ Full support |
| Slides | `gog slides` | Presentations (rarely needed, but scriptable) | ✅ Full support |
| AppScript | `gog appscript` | Automate Google Workspace (scheduled tasks, webhooks) | ✅ Full support |
| Forms | `gog forms` | Surveys, feedback collection, data gathering | ✅ Full support |

---

## Google Keep (Quick Notes)

### Use Cases
- **Van shopping reminders**: Quick lists without opening Google Drive.
- **Daily to-dos**: Ephemeral notes that don't clutter the vault.
- **Voice memos**: Keep captures voice → text on mobile.
- **Shared checklists**: Collaborate with family on grocery lists.

### Commands

**List all notes:**
```bash
gog keep list -j | jq '.notes[] | {id, title, text}'
```

**Create a note:**
```bash
gog keep create --title "Van Supplies" --text "milk, eggs, bread"
```

**Search notes:**
```bash
gog keep search "groceries"
```

**Get note by ID:**
```bash
gog keep get "1a2b3c" -j | jq '.text'
```

**Update a note** (via Drive if needed):
Keep CLI is read-only; to update, export to Drive as a Document, edit, then export back.

### Integration Tips
- Use `gog keep list -j` in scripts to pull live shopping lists.
- Parse notes for tags (`#shopping`, `#van-maintenance`) to categorize.
- Consider Keep for **ephemeral data** (things that change daily).
- Use **vault** for permanent knowledge (things you want to keep forever).

---

## Google Contacts (CRM)

### Use Cases
- **Add a person**: "Who is this creator? Add them to my contacts."
- **Contact lookup**: "What's the phone number for [person]?"
- **Directory search**: Find all contacts with a specific company.
- **Integration with People CRM skill**: Keep Contacts + vault `People/` in sync.

### Commands

**Search contacts:**
```bash
gog contacts search "Mike Johnson" -j | jq '.people[] | {names, emailAddresses, phoneNumbers}'
```

**List all contacts:**
```bash
gog contacts list -j | jq '.people[] | {names, emailAddresses}'
```

**Get contact details:**
```bash
gog contacts get "people/c1234567890" -j | jq '.'
```

**Create a contact:**
```bash
gog contacts create \
  --given-name "Alice" \
  --family-name "Smith" \
  --email "alice@example.com" \
  --phone "+1-555-1234" \
  -j
```

**Update a contact:**
```bash
gog contacts update "people/c1234567890" \
  --given-name "Alice" \
  --family-name "Smith" \
  --email "alice.smith@example.com"
```

**Delete a contact:**
```bash
gog contacts delete "people/c1234567890" --force
```

### Integration Tips
- **Resource Name Format**: `people/c<id>` (get from list output).
- **People Skill Sync**: When adding a creator to vault `People/<Name>.md`, also add to Contacts with handles/URLs.
- **Search is case-insensitive**: Works with partial names.
- **Directory search**: Use `gog contacts directory <query>` for organization lookups.

---

## Google Docs (Documents)

### Use Cases
- **Meeting notes**: Auto-generate meeting notes, store in Drive.
- **Auto-generated reports**: Script creates reports and emails them.
- **Collaborative drafts**: Create docs for others to review/edit.
- **Archive documents**: Export old docs as PDFs to Drive.

### Commands

**List docs** (via Drive):
```bash
gog drive list --mime-type "application/vnd.google-apps.document" -j | jq '.files[] | {id, name}'
```

**Create a doc:**
```bash
gog docs create "Meeting Notes 2026-02-28" -j | jq '.id'
```

**Get doc content as text:**
```bash
gog docs cat "1a2b3c_docId" | head -50
```

**Get doc metadata:**
```bash
gog docs info "1a2b3c_docId" -j | jq '{title, mimeType, webViewLink}'
```

**Export a doc as PDF/DOCX:**
```bash
gog docs export "1a2b3c_docId" --format pdf --output meeting-notes.pdf
```

**Copy a doc (template):**
```bash
gog docs copy "1a2b3c_docId" "New Meeting Notes" -j | jq '.id'
```

**List comments on a doc:**
```bash
gog docs comments "1a2b3c_docId" -j | jq '.comments[] | {author, content}'
```

**List tabs in a doc:**
```bash
gog docs list-tabs "1a2b3c_docId" -j | jq '.tabs[] | {title, id}'
```

### Integration Tips
- **Doc IDs**: Found in Drive file list or in the URL (`/document/d/<id>/`).
- **Templating**: Copy a template doc, then use it as the base for new docs.
- **Automation**: Create scheduled reports with `gog appscript` + Drive export.
- **Comments**: Pull comments via API for review workflows.
- **No direct edit**: `gog docs cat` reads only; edit via Drive API or use AppScript.

---

## Google Slides (Presentations)

### Use Cases
- **Automated slide decks**: Generate presentations from markdown/data.
- **Image galleries**: Add images as full-bleed slides.
- **Rarely needed**: Manual deck creation is faster than scripting.

### Commands

**Create a presentation:**
```bash
gog slides create "RC Competition Scorecard" -j | jq '.presentationId'
```

**Create from markdown:**
```bash
gog slides create-from-markdown "Event Itinerary" --input itinerary.md -j
```

**Get presentation metadata:**
```bash
gog slides info "1a2b3c_presentationId" -j | jq '{title, slideCount, webViewLink}'
```

**Copy a presentation (template):**
```bash
gog slides copy "1a2b3c_presentationId" "New Event Deck" -j | jq '.presentationId'
```

**Add a slide with image:**
```bash
gog slides add-slide "1a2b3c_presentationId" "photo.jpg" \
  --speaker-notes "Day 1 overview"
```

**List slides:**
```bash
gog slides list-slides "1a2b3c_presentationId" -j | jq '.slides[] | {title, objectId}'
```

**Export presentation as PDF/PPTX:**
```bash
gog slides export "1a2b3c_presentationId" --format pdf --output event.pdf
```

### Integration Tips
- **Markdown to Slides**: Use `create-from-markdown` for auto-generating decks.
- **Full-bleed images**: `add-slide` with image creates professional gallery slides.
- **Templating**: Copy a template presentation for consistent styling.
- **Speaker notes**: Include with `--speaker-notes` for presenter guides.

---

## Google Apps Script (Automation)

### Use Cases
- **Scheduled tasks**: Run scripts daily (email summaries, backup tasks).
- **Webhook handlers**: Respond to external events (GitHub commits, form submissions).
- **Workspace automation**: Sync Drive ↔ Sheets ↔ Calendar automatically.
- **Custom functions**: Add formulas to Sheets (`=CUSTOM_FUNCTION()`).

### Commands

**Create an Apps Script project:**
```bash
gog appscript create --title "Van Logistics Automation" -j | jq '.scriptId'
```

**Get script metadata:**
```bash
gog appscript get "1a2b3c_scriptId" -j | jq '{scriptId, title, deployments}'
```

**View script content:**
```bash
gog appscript content "1a2b3c_scriptId" | head -50
```

**Run a deployed function:**
```bash
gog appscript run "1a2b3c_scriptId" "myFunction" \
  --parameters '["arg1", "arg2"]' -j | jq '.response'
```

### Integration Tips
- **Deployment**: Create a deployable version of the script via Google Cloud Console.
- **Environment variables**: Use Properties Service to store API keys/secrets.
- **Logging**: Use `Logger.log()` in AppScript, check logs in Console.
- **Triggers**: Set up time-based triggers (daily, hourly) via Apps Script UI or API.
- **Sync pattern**: Use AppScript to sync between Sheets ↔ Drive ↔ Calendar.

### Common Patterns

**Daily task runner:**
```javascript
function myDailyTask() {
  var sheet = SpreadsheetApp.getActiveSheet();
  var data = sheet.getDataRange().getValues();
  // Process data, send emails, etc.
  Logger.log('Task completed at ' + new Date());
}
```

**Scheduled via time-based trigger** (set up in UI or API):
```javascript
function installTrigger() {
  ScriptApp.newTrigger("myDailyTask")
    .timeBased()
    .everyDays(1)
    .atHour(9)
    .create();
}
```

---

## Google Forms (Surveys & Data Collection)

### Use Cases
- **Event feedback**: Quick surveys after poker runs, RC events.
- **Data gathering**: Collect structured input (not just text).
- **Sign-up forms**: Track RSVPs for trips, events.
- **Response analysis**: Aggregate responses into Sheets.

### Commands

**Create a form:**
```bash
gog forms create --title "RC Competition Feedback" -j | jq '.formId'
```

**Get form metadata:**
```bash
gog forms get "1a2b3c_formId" -j | jq '{title, items, responderUri}'
```

**Create a linked sheet for responses:**
```bash
gog forms create --title "Event Survey" \
  --destination-sheet-id "1x2y3z_sheetId" -j
```

**Get form responses:**
```bash
gog forms responses list "1a2b3c_formId" -j | jq '.responses[] | {timestamp, answers}'
```

**Count responses:**
```bash
gog forms responses list "1a2b3c_formId" -j | jq '.responses | length'
```

### Integration Tips
- **Linked Sheets**: Form responses auto-populate a Google Sheet for analysis.
- **Sharing**: Use Drive `share` to distribute form URLs to attendees.
- **Quizzes**: Forms support scoring (auto-grade quizzes).
- **Response analysis**: Use Sheets + Data Studio for dashboards.
- **Embed**: Can embed forms in websites or Discord (if public).

---

## gog Flags & Common Patterns

### Universal Flags
```bash
-j, --json              # Output JSON (best for scripting)
-p, --plain             # TSV output (parseable, no colors)
--dry-run               # Preview changes without applying
-y, --force             # Skip confirmation prompts
--no-input              # Fail instead of prompting (CI-friendly)
--select=fields         # Pick specific fields in JSON output
```

### Auth & Account Switching
```bash
-a, --account=email     # Use specific Google account (defaults to $GOG_ACCOUNT)
--service-account=path  # Use service account JSON (for APIs)
--impersonate=email     # Impersonate user (with service account)
```

### Helpful Patterns

**Get IDs from lists:**
```bash
gog keep list -j | jq '.notes[0].id'
gog contacts list -j | jq '.people[0].resourceName'
gog slides list -slides -j | jq '.presentations[0].presentationId'
```

**Conditional logic:**
```bash
if gog contacts search "Alice" -j | jq -e '.people | length > 0'; then
  echo "Alice exists"
else
  gog contacts create --given-name "Alice" --email "alice@example.com"
fi
```

**Batch operations:**
```bash
gog keep list -j | jq -r '.notes[] | select(.title | contains("TODO")) | .id' | \
  while read id; do gog keep get "$id"; done
```

---

## Troubleshooting

| Issue | Solution |
|-------|----------|
| `401 Unauthorized` | Check `$GOG_ACCOUNT` env var, re-authenticate: `gog auth login` |
| `resource not found` | Verify resource ID format (e.g., `people/c123`, not just `c123`) |
| `Field validation failed` | Check required fields (e.g., `create` requires `--title`) |
| JSON parsing error | Add `-j` flag and pipe to `jq` for validation |
| Rate limit exceeded | Add delay between batch operations (1-2 sec per call) |

---

## Integration with Other Skills

- **people-crm**: Sync Contacts ↔ vault `People/` notes automatically.
- **van-kitchen**: Use Keep for shopping lists, sync with Tasks.
- **obsidian-tasks**: Keep ephemeral tasks in Keep, permanent tasks in vault.
- **doc-coauthoring**: Use Docs for collaborative drafting before finalizing in vault.

---

## References

- `gog` CLI: `~/.local/bin/gog` v0.11.0
- Account: `azorel@gmail.com` (default)
- All services use OAuth2 via Google Workspace API (microservices model).
