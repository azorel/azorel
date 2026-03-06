-- Azorel Inbox Processing Database
-- Stores processed content for ikino to vault when online

CREATE TABLE IF NOT EXISTS inbox_items (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    message_id TEXT UNIQUE NOT NULL,
    channel_id TEXT NOT NULL,
    content_type TEXT NOT NULL,  -- youtube, github, article, braindump, task, shopping, van, question
    raw_text TEXT NOT NULL,
    url TEXT,
    created_at TEXT DEFAULT (datetime('now')),
    processed_at TEXT,
    status TEXT DEFAULT 'pending',  -- pending, processing, processed, dispatched, failed
    dispatched_to TEXT,  -- ikino, brittany, self
    error TEXT
);

CREATE TABLE IF NOT EXISTS youtube_processed (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    inbox_item_id INTEGER REFERENCES inbox_items(id),
    video_id TEXT UNIQUE NOT NULL,
    title TEXT,
    channel_name TEXT,
    channel_id TEXT,
    duration_seconds INTEGER,
    description TEXT,
    transcript_clean TEXT,
    analysis TEXT,  -- Gemini deep-dive output
    creator_name TEXT,
    tags TEXT,  -- JSON array
    processed_at TEXT DEFAULT (datetime('now')),
    vaulted INTEGER DEFAULT 0,  -- 0=pending, 1=ikino picked up
    vaulted_at TEXT
);

CREATE TABLE IF NOT EXISTS github_processed (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    inbox_item_id INTEGER REFERENCES inbox_items(id),
    repo_url TEXT NOT NULL,
    owner TEXT,
    repo_name TEXT,
    description TEXT,
    stars INTEGER,
    language TEXT,
    topics TEXT,  -- JSON array
    readme_summary TEXT,
    processed_at TEXT DEFAULT (datetime('now')),
    vaulted INTEGER DEFAULT 0,
    vaulted_at TEXT
);

CREATE TABLE IF NOT EXISTS articles_processed (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    inbox_item_id INTEGER REFERENCES inbox_items(id),
    url TEXT NOT NULL,
    title TEXT,
    author TEXT,
    domain TEXT,
    content_summary TEXT,
    key_points TEXT,  -- JSON array
    processed_at TEXT DEFAULT (datetime('now')),
    vaulted INTEGER DEFAULT 0,
    vaulted_at TEXT
);

CREATE TABLE IF NOT EXISTS x_processed (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    inbox_item_id INTEGER REFERENCES inbox_items(id),
    tweet_url TEXT,
    author TEXT,
    author_handle TEXT,
    content TEXT,
    analysis TEXT,
    processed_at TEXT DEFAULT (datetime('now')),
    vaulted INTEGER DEFAULT 0,
    vaulted_at TEXT
);

-- Index for ikino sync queries
CREATE INDEX IF NOT EXISTS idx_yt_unvaulted ON youtube_processed(vaulted) WHERE vaulted = 0;
CREATE INDEX IF NOT EXISTS idx_gh_unvaulted ON github_processed(vaulted) WHERE vaulted = 0;
CREATE INDEX IF NOT EXISTS idx_art_unvaulted ON articles_processed(vaulted) WHERE vaulted = 0;
CREATE INDEX IF NOT EXISTS idx_x_unvaulted ON x_processed(vaulted) WHERE vaulted = 0;
CREATE INDEX IF NOT EXISTS idx_inbox_status ON inbox_items(status);
