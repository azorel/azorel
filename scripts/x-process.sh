#!/bin/bash
# x-process.sh — Azorel X/Twitter post processor
# Fetches tweet content via Grok x_search, analyzes, stores in inbox.db
# Usage: x-process.sh <tweet_url> [inbox_item_id]

set -euo pipefail
source ~/.env 2>/dev/null || true

URL="$1"
ITEM_ID="${2:-}"
DB="$HOME/.openclaw/workspace/data/inbox.db"

# Extract tweet info from URL
AUTHOR_HANDLE=$(echo "$URL" | grep -oP '(?:twitter\.com|x\.com)/([^/]+)' | sed 's|.*[/]||')

echo "Processing X post: $URL (by @${AUTHOR_HANDLE})"

# Check if already processed
EXISTS=$(sqlite3 "$DB" "SELECT COUNT(*) FROM x_processed WHERE tweet_url='$(echo "$URL" | sed "s/'/''/g")';")
if [ "$EXISTS" -gt 0 ]; then
    echo "Already processed: $URL"
    exit 0
fi

# Use Grok x_search to get tweet content + context
RESULT=$(curl -s "https://api.x.ai/v1/responses" \
    -H "Content-Type: application/json" \
    -H "Authorization: Bearer ${XAI_API_KEY}" \
    -d "$(jq -n --arg url "$URL" --arg handle "$AUTHOR_HANDLE" '{
        model: "grok-4-1-fast-non-reasoning",
        input: [{role:"user",content:("Find and analyze this tweet: " + $url + " by @" + $handle + ". Return: 1) The full tweet text 2) Key points or claims 3) Why this matters 4) Related context")}],
        tools: [{type: "x_search"}]
    }')" 2>/dev/null)

# Extract the analysis from Grok's response
CONTENT=$(echo "$RESULT" | jq -r '.output[] | select(.type=="message") | .content[].text' 2>/dev/null | head -c 5000)
AUTHOR=$(echo "$RESULT" | jq -r '.output[] | select(.type=="message") | .content[].text' 2>/dev/null | grep -oP '@\w+' | head -1 | sed 's/@//')

if [ -z "$CONTENT" ]; then
    CONTENT="Could not fetch tweet content"
fi

if [ -z "$AUTHOR" ]; then
    AUTHOR="$AUTHOR_HANDLE"
fi

# Store in database
sqlite3 "$DB" "INSERT OR IGNORE INTO x_processed 
    (inbox_item_id, tweet_url, author, author_handle, content, analysis)
    VALUES 
    ($([ -n "$ITEM_ID" ] && echo "$ITEM_ID" || echo "NULL"),
     '$(echo "$URL" | sed "s/'/''/g")',
     '$(echo "$AUTHOR" | sed "s/'/''/g")',
     '$(echo "$AUTHOR_HANDLE" | sed "s/'/''/g")',
     '$(echo "$CONTENT" | head -c 2000 | sed "s/'/''/g")',
     '$(echo "$CONTENT" | sed "s/'/''/g")');"

echo "Stored in inbox.db: @${AUTHOR_HANDLE} tweet"
