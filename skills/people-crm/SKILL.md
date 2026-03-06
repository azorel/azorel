---
name: people-crm
description: "Manage the People vault CRM. Use when: adding a new person/creator from a conversation or video, updating an existing person's note, syncing the creators.json CRM with vault People/ notes, or looking up a person's handles/context. The People/ folder is the source of truth for all contacts (personal, creators, companies)."
---

# People CRM Skill

The vault People/ folder holds notes for everyone Mike knows or tracks — personal contacts, YouTube creators, companies, van life creators, AI/tech people.

**Vault path:** `/mnt/c/Users/midni/vault/People/`
**CRM note (single source of truth):** `/mnt/c/Users/midni/vault/ikino/CRM/Creators CRM.md`
**⚠️ No separate JSON** — scripts read the vault markdown table directly via `scripts/crm-list.sh`

## Adding a New Person

**Always spawn a sub-agent to run the script — never manually edit the CRM table:**
```bash
bash /home/ikino/.openclaw/workspace/scripts/crm-add.sh "<Name>" "<segment>" "<twitter>" "<instagram>" "<youtube>" "<github>"
```
Segments: `ai`, `rc`, `vanlife`, `contact`, `company`. Use `-` for missing fields.
The script handles dedup, link formatting, and table insertion correctly.

Then create the People/ note using the template below.

### Creator Note Template
```markdown
---
tags:
  - person/creator
  - source/youtube      # if YouTube creator
  - source/twitter      # if on X/Twitter
  - topic/ai            # adjust to topic
type: contact
updated: YYYY-MM-DD
---

# [Name]

## Handles
- X/Twitter: @handle
- YouTube: [@channel](https://www.youtube.com/@channel/videos)
- GitHub: username (if applicable)
- Instagram: @handle (if applicable)

## About
One-line description of who they are and why tracked.

## Last 10 YouTube posts
- **YYYY-MM-DD** — Title (https://www.youtube.com/watch?v=ID)

## Last 10 X/Twitter posts
- **YYYY-MM-DD** — Content snippet

## Notes
Additional context.

## Related
- [[Vault note wikilinks]]
```

### Personal Contact Template
```markdown
---
tags:
  - person/family       # or person/contact
  - type/contact
type: contact
---

# [Name]

**Relationship:** [how you know them]
**Contact:** [phone/email if known]
**Birthday:** YYYY-MM-DD (if known)

## Notes
```

## Updating a Person

1. Read their existing note
2. Update handles, recent posts, notes section
3. Update `updated: YYYY-MM-DD` in frontmatter
4. If a creator — also update `creators.json`

## Syncing CRM JSON with People/ Folder

`creators.json` tracks active creators for automated fetching (Twitter, YouTube, GitHub).
When adding a creator to the vault, also add to creators.json if they should be actively monitored.

### creators.json entry format:
```json
{
  "name": "Display Name",
  "category": "topic/subtopic",
  "youtube": "YouTube Channel Name",
  "youtubeHandle": "@handle",
  "twitter": "@handle",
  "active": true,
  "contact": "Vault Filename.md",
  "notes": "Why tracked, what to watch for"
}
```

Set `"active": false` to stop monitoring without deleting.

## City/Location Wikilinks

Always use wikilinks for cities where vault notes exist:
- Kamloops → `[[Kamloops-BC|Kamloops]]`
- Penticton → `[[Penticton-BC|Penticton]]`
- Nanaimo → `[[Nanaimo-BC|Nanaimo]]`

## Naming Conventions

- File names: `First Last.md` for people, `Channel Name.md` for creators
- Tags: `person/creator`, `person/family`, `person/contact`
- Source tags: `source/youtube`, `source/twitter`, `source/github`
- Topic tags: `topic/ai`, `topic/van-life`, `topic/automotive`, `topic/business`

## CRM Dashboard

`People/CRM Dashboard.md` — hub note linking all contacts. Update when adding new people.

## Critical Rules (learned from mistakes)

### CRM Table Edits — MANDATORY
- **Always spawn a sub-agent to run `crm-add.sh`** — never manually edit the markdown table
- Sub-agents that freehand-edit the table will append rows outside it, breaking the format
- Script: spawn a sub-agent to run `bash /home/ikino/.openclaw/workspace/scripts/crm-add.sh "<Name>" "<segment>" ...`

### Vault Note Placement
- People notes → `vault/People/<Name>.md`
- Spawn a sub-agent to run `find /mnt/c/Users/midni/vault/People -iname "*name*"` before creating a note
- If exists → read and update, never overwrite
- Include `[[wikilinks]]` to ALL related vault notes (videos, tweets, knowledge notes)
- Internal links = `[[Note Name]]`, external URLs = `[text](url)`

### Creator YouTube Notes
- Always go in: `📚 Knowledge/youtube/<Creator Name>/<Title>.md`
- Spawn a sub-agent to run `ls "📚 Knowledge/youtube/"` before creating a new creator folder
- Read note frontmatter `creator:` and `channel:` fields — filename alone is not enough to identify creator

### Vault Search
- Spawn a sub-agent to run `find /mnt/c/Users/midni/vault -iname "*term*"` to search ALL levels
- Never search a single folder — two Knowledge folders existed; vault has many nested structures

## Delegation
This skill's work MUST be delegated to a sub-agent (Codex, Gemini, or Grok). The main session dispatches only.
