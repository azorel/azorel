# TOOLS.md — Azorel

## Local Database
- **inbox.db**: `~/.openclaw/workspace/data/inbox.db`
- SQLite database for all processed inbox content
- Tables: inbox_items, youtube_processed, github_processed, articles_processed, x_processed
- ikino syncs unvaulted items when online (vaulted=0 → query, vaulted=1 → synced)

## Processing Scripts (in `scripts/`)
| Script | Purpose | Usage |
|---|---|---|
| `youtube-process.sh` | Fetch metadata, transcript, Gemini analysis → DB | `bash scripts/youtube-process.sh <url> [item_id]` |
| `github-process.sh` | Fetch repo info, README summary → DB | `bash scripts/github-process.sh <url> [item_id]` |
| `article-process.sh` | Fetch content, Gemini summary → DB | `bash scripts/article-process.sh <url> [item_id]` |
| `x-process.sh` | Grok x_search analysis → DB | `bash scripts/x-process.sh <url> [item_id]` |

## API Keys (in ~/.env)
| Key | Service | Use |
|---|---|---|
| YOUTUBE_API_KEY | YouTube Data API v3 | Video metadata, channel info |
| GITHUB_TOKEN | GitHub API | Repo metadata, README |
| XAI_API_KEY | Grok/xAI | X/Twitter content via x_search |
| GEMINI_API_KEY | Gemini API | Content analysis (FREE) |

## Installed Tools
| Tool | Purpose |
|---|---|
| yt-dlp | YouTube transcript download |
| sqlite3 | Local database |
| jq | JSON processing |
| gh | GitHub CLI |
| curl | HTTP requests |
| python3 | Text processing |
| node | OpenClaw runtime |

## Gemini API Usage (FREE tier)
- Model: `gemini-2.0-flash` (15 RPM / 1500 RPD — best for processing)
- Use for: article summaries, YouTube transcript analysis, README summaries
- Endpoint: `https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent`

## Grok API ($25 budget — use sparingly)
- Model: `grok-4-1-fast-non-reasoning` (production best)
- Use for: X/Twitter content only (x_search tool)
- Endpoint: `https://api.x.ai/v1/responses`
- Cost: ~$0.003-0.005 per tweet analysis

## Database Query Examples
```bash
# Check unvaulted items (what ikino hasn't picked up yet)
sqlite3 data/inbox.db "SELECT COUNT(*) FROM youtube_processed WHERE vaulted=0;"

# List all processed YouTube videos
sqlite3 data/inbox.db "SELECT title, channel_name, processed_at FROM youtube_processed ORDER BY processed_at DESC LIMIT 10;"

# Check processing status
sqlite3 data/inbox.db "SELECT content_type, status, COUNT(*) FROM inbox_items GROUP BY content_type, status;"
```
