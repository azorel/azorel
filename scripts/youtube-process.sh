#!/bin/bash
# youtube-process.sh — Azorel YouTube processor
# Fetches metadata, transcript, runs analysis, stores in inbox.db
# Usage: youtube-process.sh <video_url> [inbox_item_id]

set -euo pipefail
source ~/.env 2>/dev/null || true

URL="$1"
ITEM_ID="${2:-}"
DB="$HOME/.openclaw/workspace/data/inbox.db"
TMP="/tmp/yt-proc"
mkdir -p "$TMP"

# Extract video ID
VID=$(echo "$URL" | grep -oP '(?:v=|youtu\.be/|shorts/)([A-Za-z0-9_-]{11})' | head -1 | sed 's/.*[=/]//')
if [ -z "$VID" ]; then
    echo "ERROR: Could not extract video ID from $URL"
    exit 1
fi

echo "Processing YouTube: $VID"

# Check if already processed
EXISTS=$(sqlite3 "$DB" "SELECT COUNT(*) FROM youtube_processed WHERE video_id='$VID';")
if [ "$EXISTS" -gt 0 ]; then
    echo "Already processed: $VID"
    exit 0
fi

# 1. Fetch metadata via YouTube API
META=$(curl -s "https://www.googleapis.com/youtube/v3/videos?id=${VID}&part=snippet,contentDetails&key=${YOUTUBE_API_KEY}")
TITLE=$(echo "$META" | jq -r '.items[0].snippet.title // "Unknown"')
CHANNEL=$(echo "$META" | jq -r '.items[0].snippet.channelTitle // "Unknown"')
CHAN_ID=$(echo "$META" | jq -r '.items[0].snippet.channelId // ""')
DESC=$(echo "$META" | jq -r '.items[0].snippet.description // ""')
DURATION=$(echo "$META" | jq -r '.items[0].contentDetails.duration // "PT0S"')
TAGS=$(echo "$META" | jq -c '.items[0].snippet.tags // []')

# Parse ISO 8601 duration to seconds
DUR_SEC=$(python3 -c "
import re, sys
d = '${DURATION}'
m = re.match(r'PT(?:(\d+)H)?(?:(\d+)M)?(?:(\d+)S)?', d)
if m:
    h, mi, s = (int(x) if x else 0 for x in m.groups())
    print(h*3600 + mi*60 + s)
else:
    print(0)
")

echo "Title: $TITLE"
echo "Channel: $CHANNEL"
echo "Duration: ${DUR_SEC}s"

# 2. Fetch transcript (skip for shorts < 180s)
TRANSCRIPT=""
ANALYSIS=""
if [ "$DUR_SEC" -gt 180 ]; then
    echo "Fetching transcript..."
    yt-dlp --skip-download --write-auto-sub --sub-format vtt --sub-lang en \
        -o "${TMP}/${VID}" "$URL" 2>/dev/null || true
    
    if [ -f "${TMP}/${VID}.en.vtt" ]; then
        # Clean VTT: remove headers, timestamps, dedup
        python3 -c "
import re, sys
lines = open('${TMP}/${VID}.en.vtt').readlines()
seen = set()
out = []
for line in lines:
    line = line.strip()
    if not line or line.startswith('WEBVTT') or line.startswith('Kind:') or line.startswith('Language:') or re.match(r'^\d{2}:', line) or re.match(r'^\d+$', line) or line.startswith('NOTE'):
        continue
    clean = re.sub(r'<[^>]+>', '', line)
    if clean and clean not in seen:
        seen.add(clean)
        out.append(clean)
print(' '.join(out))
" > "${TMP}/${VID}-clean.txt"
        TRANSCRIPT=$(cat "${TMP}/${VID}-clean.txt" | head -c 50000)
        
        # 3. Analysis via Gemini (if transcript exists)
        if [ -n "$TRANSCRIPT" ] && [ ${#TRANSCRIPT} -gt 100 ]; then
            echo "Running Gemini analysis..."
            PROMPT="Analyze this YouTube video transcript. Title: ${TITLE} by ${CHANNEL}.

Provide:
1. Core thesis / main argument (2-3 sentences)
2. Key concepts introduced (2-3 sentences each)
3. Specific techniques, tools, or products mentioned
4. Predictions or claims made
5. Actionable takeaways — what should Mike actually DO with this?
6. Notable quotes worth keeping

Transcript:
${TRANSCRIPT}"
            
            ANALYSIS=$(echo "$PROMPT" | curl -s "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=${GEMINI_API_KEY}" \
                -H 'Content-Type: application/json' \
                -d "$(jq -n --arg text "$PROMPT" '{contents:[{parts:[{text:$text}]}]}')" \
                | jq -r '.candidates[0].content.parts[0].text // "Analysis failed"' 2>/dev/null || echo "Analysis failed")
        fi
    else
        echo "No transcript available"
    fi
else
    echo "Short video (${DUR_SEC}s) — skipping transcript"
    ANALYSIS="Short video (${DUR_SEC}s). Title: ${TITLE}. Description: $(echo "$DESC" | head -c 500)"
fi

# 4. Store in database
sqlite3 "$DB" "INSERT OR IGNORE INTO youtube_processed 
    (inbox_item_id, video_id, title, channel_name, channel_id, duration_seconds, description, transcript_clean, analysis, creator_name, tags)
    VALUES 
    ($([ -n "$ITEM_ID" ] && echo "$ITEM_ID" || echo "NULL"), 
     '$(echo "$VID" | sed "s/'/''/g")', 
     '$(echo "$TITLE" | sed "s/'/''/g")', 
     '$(echo "$CHANNEL" | sed "s/'/''/g")', 
     '$(echo "$CHAN_ID" | sed "s/'/''/g")', 
     $DUR_SEC, 
     '$(echo "$DESC" | head -c 2000 | sed "s/'/''/g")', 
     '$(echo "$TRANSCRIPT" | head -c 50000 | sed "s/'/''/g")', 
     '$(echo "$ANALYSIS" | sed "s/'/''/g")', 
     '$(echo "$CHANNEL" | sed "s/'/''/g")', 
     '$(echo "$TAGS" | sed "s/'/''/g")');"

echo "Stored in inbox.db: $TITLE by $CHANNEL"

# Cleanup
rm -f "${TMP}/${VID}"* 2>/dev/null
