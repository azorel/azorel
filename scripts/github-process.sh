#!/bin/bash
# github-process.sh — Azorel GitHub repo processor
# Fetches repo metadata + README summary, stores in inbox.db
# Usage: github-process.sh <github_url> [inbox_item_id]

set -euo pipefail
source ~/.env 2>/dev/null || true

URL="$1"
ITEM_ID="${2:-}"
DB="$HOME/.openclaw/workspace/data/inbox.db"

# Extract owner/repo
REPO_PATH=$(echo "$URL" | grep -oP 'github\.com/([^/]+/[^/]+)' | sed 's|github.com/||' | sed 's|\.git$||' | sed 's|/$||')
if [ -z "$REPO_PATH" ]; then
    echo "ERROR: Could not extract repo from $URL"
    exit 1
fi

OWNER=$(echo "$REPO_PATH" | cut -d/ -f1)
REPO=$(echo "$REPO_PATH" | cut -d/ -f2)

echo "Processing GitHub: $OWNER/$REPO"

# Check if already processed
EXISTS=$(sqlite3 "$DB" "SELECT COUNT(*) FROM github_processed WHERE repo_url='https://github.com/${REPO_PATH}';")
if [ "$EXISTS" -gt 0 ]; then
    echo "Already processed: $REPO_PATH"
    exit 0
fi

# Fetch repo metadata via GitHub API
META=$(curl -s -H "Authorization: token ${GITHUB_TOKEN}" "https://api.github.com/repos/${REPO_PATH}")
DESC=$(echo "$META" | jq -r '.description // "No description"')
STARS=$(echo "$META" | jq -r '.stargazers_count // 0')
LANG=$(echo "$META" | jq -r '.language // "Unknown"')
TOPICS=$(echo "$META" | jq -c '.topics // []')

# Fetch README
README=$(curl -s -H "Authorization: token ${GITHUB_TOKEN}" \
    -H "Accept: application/vnd.github.raw" \
    "https://api.github.com/repos/${REPO_PATH}/readme" 2>/dev/null | head -c 10000)

# Summarize README via Gemini
README_SUMMARY=""
if [ -n "$README" ] && [ ${#README} -gt 100 ]; then
    PROMPT="Summarize this GitHub repo README in 3-5 bullet points. Focus on: what it does, key features, how to use it. Repo: ${OWNER}/${REPO}

README:
${README}"
    
    README_SUMMARY=$(echo "$PROMPT" | curl -s "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=${GEMINI_API_KEY}" \
        -H 'Content-Type: application/json' \
        -d "$(jq -n --arg text "$PROMPT" '{contents:[{parts:[{text:$text}]}]}')" \
        | jq -r '.candidates[0].content.parts[0].text // "Summary failed"' 2>/dev/null || echo "Summary failed")
fi

# Store in database
sqlite3 "$DB" "INSERT OR IGNORE INTO github_processed 
    (inbox_item_id, repo_url, owner, repo_name, description, stars, language, topics, readme_summary)
    VALUES 
    ($([ -n "$ITEM_ID" ] && echo "$ITEM_ID" || echo "NULL"),
     'https://github.com/${REPO_PATH}',
     '$(echo "$OWNER" | sed "s/'/''/g")',
     '$(echo "$REPO" | sed "s/'/''/g")',
     '$(echo "$DESC" | sed "s/'/''/g")',
     $STARS,
     '$(echo "$LANG" | sed "s/'/''/g")',
     '$(echo "$TOPICS" | sed "s/'/''/g")',
     '$(echo "$README_SUMMARY" | sed "s/'/''/g")');"

echo "Stored in inbox.db: $OWNER/$REPO (⭐ $STARS, $LANG)"
