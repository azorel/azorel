#!/bin/bash
# article-process.sh — Azorel article/URL processor
# Fetches page content, summarizes via Gemini, stores in inbox.db
# Usage: article-process.sh <url> [inbox_item_id]

set -euo pipefail
source ~/.env 2>/dev/null || true

URL="$1"
ITEM_ID="${2:-}"
DB="$HOME/.openclaw/workspace/data/inbox.db"
DOMAIN=$(echo "$URL" | grep -oP '(?:https?://)?(?:www\.)?([^/]+)' | sed 's|.*://||' | sed 's|www\.||')

echo "Processing article: $URL"

# Check if already processed
EXISTS=$(sqlite3 "$DB" "SELECT COUNT(*) FROM articles_processed WHERE url='$(echo "$URL" | sed "s/'/''/g")';")
if [ "$EXISTS" -gt 0 ]; then
    echo "Already processed: $URL"
    exit 0
fi

# Fetch content (readable text)
CONTENT=$(curl -sL --max-time 15 "$URL" | python3 -c "
import sys, re, html
text = sys.stdin.read()
# Strip HTML tags
text = re.sub(r'<script[^>]*>.*?</script>', '', text, flags=re.DOTALL)
text = re.sub(r'<style[^>]*>.*?</style>', '', text, flags=re.DOTALL)
text = re.sub(r'<[^>]+>', ' ', text)
text = html.unescape(text)
text = re.sub(r'\s+', ' ', text).strip()
print(text[:15000])
" 2>/dev/null || echo "")

if [ -z "$CONTENT" ] || [ ${#CONTENT} -lt 50 ]; then
    echo "Could not fetch content from $URL"
    # Still store with minimal info
    sqlite3 "$DB" "INSERT OR IGNORE INTO articles_processed 
        (inbox_item_id, url, title, domain, content_summary, key_points)
        VALUES ($([ -n "$ITEM_ID" ] && echo "$ITEM_ID" || echo "NULL"),
        '$(echo "$URL" | sed "s/'/''/g")', 'Unknown', '$(echo "$DOMAIN" | sed "s/'/''/g")', 
        'Could not fetch content', '[]');"
    exit 0
fi

# Extract title (first meaningful text block)
TITLE=$(echo "$CONTENT" | grep -oP '.{10,100}' | head -1 | head -c 100)

# Summarize via Gemini
PROMPT="Summarize this article in a structured format:
1. Title and author (if detectable)
2. Core argument (2-3 sentences)  
3. Key points (bullet list, max 5)
4. Actionable takeaways for a van-dwelling RC hobbyist who tinkers with AI

URL: $URL
Content:
$(echo "$CONTENT" | head -c 12000)"

RESULT=$(echo "$PROMPT" | curl -s "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=${GEMINI_API_KEY}" \
    -H 'Content-Type: application/json' \
    -d "$(jq -n --arg text "$PROMPT" '{contents:[{parts:[{text:$text}]}]}')" \
    | jq -r '.candidates[0].content.parts[0].text // "Summary failed"' 2>/dev/null || echo "Summary failed")

# Extract structured fields
SUMMARY=$(echo "$RESULT" | head -c 5000)

# Store in database
sqlite3 "$DB" "INSERT OR IGNORE INTO articles_processed 
    (inbox_item_id, url, title, author, domain, content_summary, key_points)
    VALUES 
    ($([ -n "$ITEM_ID" ] && echo "$ITEM_ID" || echo "NULL"),
     '$(echo "$URL" | sed "s/'/''/g")',
     '$(echo "$TITLE" | sed "s/'/''/g")',
     '',
     '$(echo "$DOMAIN" | sed "s/'/''/g")',
     '$(echo "$SUMMARY" | sed "s/'/''/g")',
     '[]');"

echo "Stored in inbox.db: $TITLE ($DOMAIN)"
