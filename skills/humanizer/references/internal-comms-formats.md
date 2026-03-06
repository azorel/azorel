# Internal Communications Formats

Standard formats for internal team communications. Use as templates when writing updates, reports, and team communications.

---

## 3P Update (Progress, Plans, Problems)

Used for weekly or bi-weekly team standup updates.

### Structure

```markdown
## [Your Name / Team] — Week of [DATE]

### Progress
- [Completed item 1]
- [Completed item 2]
- [Significant accomplishment with metrics if available]

### Plans
- [Upcoming priority 1 (timeline)]
- [Upcoming priority 2 (timeline)]
- [Stretch goal / nice-to-have]

### Problems / Blockers
- [Blocker 1: context, impact, needed help]
- [Blocker 2: context, impact, needed help]

(Or "No blockers" if clear)
```

### Tone

- Factual and concise
- No fluff; skip "busy week!" opening
- Problems stated honestly without blame
- Future plans specific with dates

### Example

```markdown
## ikino — Week of Feb 24

### Progress
- Completed skill-creator SKILL.md (comprehensive guide with eval methodology)
- Merged 6 Anthropic skills into workspace (doc-coauthoring, improved humanizer, design patterns)
- Fixed WebFetch issue on WSL2 (was permissions problem, now resolved)

### Plans
- Deploy enhanced journal-to-post skill (3P format + newsletter support)
- Audit vault for broken wikilinks (2 hours estimated)
- Schedule Q1 planning session with Mike

### Problems
- Playwright not installed on WSL2 (need to decide: install vs. skip web-testing skill)
- Two Anthropic skills rely on proprietary APIs we don't have (docx/pdf) — skipping those
```

---

## Status Report

Used for project status, incident reports, or progress toward goals.

### Structure

```markdown
# [Project Name] Status Report — [DATE]

## Executive Summary
[One paragraph: what's the status, what's notable?]

## Current Status
- **Overall:** [On Track / At Risk / Off Track]
- **Completion:** [X%] of milestone complete
- **Timeline:** [On schedule / Delayed by X / Early]

## Key Accomplishments
- [Major win 1]
- [Major win 2]

## Current Work
- [Active item 1]
- [Active item 2]

## Blockers / Risks
- **[Blocker name]**: Impact [if not resolved]. Next steps: [action]

## Next Steps (Next Week / Sprint)
- [Priority 1]
- [Priority 2]
- [Priority 3]
```

### Tone

- Professional but direct
- Specific numbers and dates
- Honest about risks and delays
- Clear ownership of next steps

### Example

```markdown
# Skill Merger Project — Status Report — Feb 28

## Executive Summary
On track. Audited 23 Anthropic + workspace skills, created 2 new skills (skill-creator, doc-coauthoring), enhanced 2 existing. Report complete; merges in progress.

## Current Status
- **Overall:** On Track
- **Completion:** 75% (design phase done; code in progress)
- **Timeline:** On schedule

## Key Accomplishments
- Completed comprehensive skill audit (16 Anthropic + 7 workspace)
- Identified 3 high-value merges; 6 unsafe-for-WSL2 patterns to skip
- Created skill-creator skill (comprehensive methodology)
- Created doc-coauthoring skill (3-stage workflow)

## Current Work
- Enhancing journal-to-post (multi-format output)
- Creating design-principles reference
- Writing audit report + Discord notification

## Blockers / Risks
- None at this stage. All decisions made, no external dependencies.

## Next Steps
- Deploy enhanced journal-to-post skill
- Verify webapp-testing Playwright dependency
- Post completion report to #skinnybean
```

---

## FAQ Response Format

Used for answering frequently asked questions in documentation or team spaces.

### Structure

```markdown
## [Question]

**Short Answer:**
[1-2 sentence answer]

**Details:**
[Additional context, examples, or explanation]

**Related Questions:**
- [Link to related FAQ]
- [Link to related doc]
```

### Tone

- Direct and clear
- Anticipate follow-up questions
- Link to related resources
- No unnecessary explanation

### Example

```markdown
## How do I enable a skill?

**Short Answer:**
Skills are automatically available in Claude; no setup needed. They appear in the `available_skills` list when relevant to your task.

**Details:**
Skills are loaded from `/home/ikino/.openclaw/workspace/skills/`. When you ask Claude to do something matching a skill's description, Claude automatically consults that skill.

To create a new skill, read `skills/skill-creator/SKILL.md`.

**Related Questions:**
- [How do I create a skill?](docs/skill-creator.md)
- [Where are skills stored?](docs/workspace-structure.md)
```

---

## Incident Report

Used when something goes wrong and needs documentation.

### Structure

```markdown
# Incident Report: [Brief Description]

## Summary
[One sentence describing what happened]

## Timeline
- **HH:MM** — [What happened / What was noticed]
- **HH:MM** — [Investigation step]
- **HH:MM** — [Root cause identified]
- **HH:MM** — [Fixed]
- **HH:MM** — [Verified resolved]

## Root Cause
[Why did this happen? What was the underlying issue?]

## Impact
- **Users affected:** [Count if applicable]
- **Duration:** [How long was it broken]
- **Data affected:** [If any]

## Resolution
[What did we do to fix it?]

## Prevention
[How do we prevent this in the future?]
- [Action 1]
- [Action 2]

## Owners
- **Incident commander:** [Name]
- **Resolution owner:** [Name]
- **Follow-up (prevention):** [Name]
```

### Tone

- Factual; no blame
- Specific timeline and actions
- Honest about root cause
- Forward-looking on prevention

### Example

```markdown
# Incident Report: vault-query.sh Script Failure (2026-02-28)

## Summary
vault-query.sh stopped working due to missing environment variable on WSL2 Ubuntu.

## Timeline
- **14:30** — Claude tried to use vault-query.sh, got "VAULT_PATH not found" error
- **14:35** — Diagnosed missing OBSIDIAN_VAULT env var in ~/.env
- **14:40** — Added OBSIDIAN_VAULT=/mnt/c/Users/midni/vault to ~/.env
- **14:42** — Tested; script works again
- **14:45** — Verified in two sessions; issue resolved

## Root Cause
~/.env file wasn't sourced in new bash session. Script relies on OBSIDIAN_VAULT env var but no fallback.

## Impact
- Users: 1 (main agent)
- Duration: 15 minutes
- Data affected: None (read-only operation)

## Resolution
Added env var to ~/.env and sourced in session.

## Prevention
- Add `.env` sourcing to session initialization script
- Add fallback to script (check if var is set, use default if not)
- Document required env vars in TOOLS.md
```

---

## Project Announcement (Internal)

Used to announce new projects, changes, or initiatives to the team.

### Structure

```markdown
# [Announcement Title]

**TL;DR:** [One sentence summary]

## What's Happening
[What is this about? Why now?]

## How It Affects You
- **Your role:** [Specific impact]
- **Timeline:** [When will you notice impact?]
- **Action needed:** [Is this FYI only, or do you need to do something?]

## Key Dates
- **[Date]** — [Milestone]
- **[Date]** — [Milestone]

## More Information
- [Link to doc]
- [Link to project]
- [Contact person for questions]
```

### Tone

- Positive but clear
- Action-oriented (what's changing? what should I do?)
- Anticipate questions
- Easy to scan

### Example

```markdown
# New Skills Now Available

**TL;DR:** We've added skill-creator and doc-coauthoring to make building and refining workflows easier.

## What's Happening
We merged improvements from Anthropic's skill library with our existing skills. Two new skills make it easier to:
1. Create reusable skills from successful workflows (skill-creator)
2. Collaborate on documents with structured iteration (doc-coauthoring)

## How It Affects You
- **You'll notice:** Two new skills in your available skills list
- **You can use them:** When creating new skills or writing documents
- **Action needed:** Nothing — they're ready to use

## More Information
- skill-creator: `/home/ikino/.openclaw/workspace/skills/skill-creator/SKILL.md`
- doc-coauthoring: `/home/ikino/.openclaw/workspace/skills/doc-coauthoring/SKILL.md`
- Questions? See memory/skill-merge-2026-02-28.md
```

---

## Writing Tips for All Formats

### Be Specific

**Vague:**
> "We're making progress on the project."

**Specific:**
> "We shipped the auth system (95% login completion) and are now investigating latency issues (investigating concurrent request handling in legacy service)."

---

### Lead with Actions

**Weak:**
> "There was a problem with the database, and we fixed it."

**Strong:**
> "Database indexing issue caused 30-second query timeouts. Fixed by adding index on user_id. Now responding in <100ms."

---

### Use Metrics When Possible

- Completion percentage (75% done)
- Time estimates (2 weeks, completed in 3 days)
- Numbers (100 items processed, 3 blockers)
- Error rates or performance changes

---

### Avoid These Phrases

| Weak | Better |
|------|--------|
| "Working on it" | [Specific status: what % done, what's next] |
| "Challenges" (vague) | [Specific blocker: X is blocking Y because Z] |
| "Moving forward" | [Next concrete steps with dates] |
| "I learned that..." | [Show, don't tell — what changed in behavior/process?] |
| "Busy week" | [List actual accomplishments] |

---

## Format Selection Guide

| Situation | Format | Frequency |
|-----------|--------|-----------|
| Team weekly standup | 3P Update | Weekly |
| Project milestone report | Status Report | Weekly or monthly |
| Answer common question | FAQ | As needed |
| Something broke | Incident Report | When it happens |
| New policy/project launch | Announcement | One-time |
| Documentation | FAQ | Ongoing |

---

## Quick Checklist

Before sending any internal communication:

- [ ] **Specific, not vague** — Metrics, dates, action items?
- [ ] **Clear action** — What should the reader do (if anything)?
- [ ] **Honest about blockers** — Problems stated clearly?
- [ ] **Easy to skim** — Headers, bullets, short paragraphs?
- [ ] **Appropriate length** — Can this be shorter?

