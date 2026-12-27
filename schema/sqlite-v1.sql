-- Search-to-Lead Workbench — Stack-Agnostic SQLite Schema Contract (v1.1.0)
-- Zero-PII, Zero-Raw-IP, Multi-Site Partitioned, Timezone-Explicit, Vintage-Tracked.
-- Every fact table stores `data_state` ('preliminary' | 'settled') and `synced_at_utc`
-- to support 4-day rolling idempotent UPSERT backfills across delayed APIs.

PRAGMA journal_mode = WAL;
PRAGMA foreign_keys = ON;

-- ---------------------------------------------------------------------------
-- 1. Google Search Console (GSC) — Pacific Time (America/Los_Angeles) dates
--    Never divide single-day GSC (PT) rows directly against GA4 (property TZ).
--    Join Module 4 on rolling >=7d / 28d windows excluding trailing 48–72h.
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS gsc_daily_pt (
  site_id                TEXT NOT NULL,
  date_pt                TEXT NOT NULL,               -- YYYY-MM-DD in PT
  device                 TEXT NOT NULL DEFAULT '',    -- DESKTOP | MOBILE | TABLET | ''
  country                TEXT NOT NULL DEFAULT '',    -- normalized ISO-2 uppercase (map ISO-3 -> ISO-2 on ingest)
  page                   TEXT NOT NULL,               -- normalized path (lowercase, no query/hash, unified trailing slash)
  impressions            INTEGER NOT NULL DEFAULT 0 CHECK (impressions >= 0),
  clicks                 INTEGER NOT NULL DEFAULT 0 CHECK (clicks >= 0),
  ctr                    REAL    NOT NULL DEFAULT 0 CHECK (ctr >= 0 AND ctr <= 1),
  position               REAL    NOT NULL DEFAULT 0 CHECK (position >= 0),
  bot_click_flag         INTEGER NOT NULL DEFAULT 0 CHECK (bot_click_flag IN (0, 1)),
  bot_click_reasons_json TEXT    NOT NULL DEFAULT '[]' CHECK (json_valid(bot_click_reasons_json)),
  data_state             TEXT    NOT NULL DEFAULT 'preliminary' CHECK (data_state IN ('preliminary', 'settled')),
  synced_at_utc          TEXT    NOT NULL,
  PRIMARY KEY (site_id, date_pt, device, country, page)
);

CREATE INDEX IF NOT EXISTS idx_gsc_daily_pt_site_date
  ON gsc_daily_pt (site_id, date_pt);

CREATE INDEX IF NOT EXISTS idx_gsc_daily_pt_site_page
  ON gsc_daily_pt (site_id, page, date_pt);

CREATE TABLE IF NOT EXISTS gsc_query_daily_pt (
  site_id       TEXT NOT NULL,
  date_pt       TEXT NOT NULL,                        -- YYYY-MM-DD in PT
  device        TEXT NOT NULL DEFAULT '',
  country       TEXT NOT NULL DEFAULT '',             -- normalized ISO-2 uppercase (map ISO-3 -> ISO-2 on ingest)
  page          TEXT NOT NULL,
  query         TEXT NOT NULL,                        -- anonymized queries are omitted by GSC API
  impressions   INTEGER NOT NULL DEFAULT 0 CHECK (impressions >= 0),
  clicks        INTEGER NOT NULL DEFAULT 0 CHECK (clicks >= 0),
  ctr           REAL    NOT NULL DEFAULT 0 CHECK (ctr >= 0 AND ctr <= 1),
  position      REAL    NOT NULL DEFAULT 0 CHECK (position >= 0),
  data_state    TEXT    NOT NULL DEFAULT 'preliminary' CHECK (data_state IN ('preliminary', 'settled')),
  synced_at_utc TEXT    NOT NULL,
  PRIMARY KEY (site_id, date_pt, device, country, page, query)
);

CREATE INDEX IF NOT EXISTS idx_gsc_query_daily_pt_site_date
  ON gsc_query_daily_pt (site_id, date_pt);

-- ---------------------------------------------------------------------------
-- 2. Google Analytics 4 (GA4) — Property Timezone dates
--    Lock Module 4 joins to `landing_page` (NOT `page_path`) and filter to
--    channel_group = 'Organic Search' AND source = 'google'.
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS ga4_daily_prop (
  site_id                 TEXT NOT NULL,
  date_prop               TEXT NOT NULL,              -- YYYY-MM-DD in GA4 property timezone
  host_name               TEXT NOT NULL,              -- explicit allowlist lock (e.g. prod domain)
  channel_group           TEXT NOT NULL DEFAULT '',   -- sessionDefaultChannelGroup (incl. native 'AI Assistant')
  source                  TEXT NOT NULL DEFAULT '',   -- sessionSource
  landing_page            TEXT NOT NULL DEFAULT '',   -- normalized landingPage (session entry path)
  sessions                INTEGER NOT NULL DEFAULT 0 CHECK (sessions >= 0),
  engaged_sessions        INTEGER NOT NULL DEFAULT 0 CHECK (engaged_sessions >= 0),
  total_users             INTEGER NOT NULL DEFAULT 0 CHECK (total_users >= 0),
  new_users               INTEGER NOT NULL DEFAULT 0 CHECK (new_users >= 0),
  screen_page_views       INTEGER NOT NULL DEFAULT 0 CHECK (screen_page_views >= 0),
  engagement_duration_sec REAL    NOT NULL DEFAULT 0 CHECK (engagement_duration_sec >= 0),
  data_state              TEXT    NOT NULL DEFAULT 'preliminary' CHECK (data_state IN ('preliminary', 'settled')),
  synced_at_utc           TEXT    NOT NULL,
  PRIMARY KEY (site_id, date_prop, host_name, channel_group, source, landing_page)
);

CREATE INDEX IF NOT EXISTS idx_ga4_daily_prop_site_date
  ON ga4_daily_prop (site_id, date_prop);

CREATE INDEX IF NOT EXISTS idx_ga4_daily_prop_landing
  ON ga4_daily_prop (site_id, landing_page, channel_group, source);

CREATE TABLE IF NOT EXISTS ga4_country_daily_prop (
  site_id                 TEXT NOT NULL,
  date_prop               TEXT NOT NULL,              -- YYYY-MM-DD in GA4 property timezone
  host_name               TEXT NOT NULL,
  country                 TEXT NOT NULL DEFAULT '',   -- normalized ISO-2 uppercase
  sessions                INTEGER NOT NULL DEFAULT 0 CHECK (sessions >= 0),
  engaged_sessions        INTEGER NOT NULL DEFAULT 0 CHECK (engaged_sessions >= 0),
  total_users             INTEGER NOT NULL DEFAULT 0 CHECK (total_users >= 0),
  engagement_duration_sec REAL    NOT NULL DEFAULT 0 CHECK (engagement_duration_sec >= 0),
  data_state              TEXT    NOT NULL DEFAULT 'preliminary' CHECK (data_state IN ('preliminary', 'settled')),
  synced_at_utc           TEXT    NOT NULL,
  PRIMARY KEY (site_id, date_prop, host_name, country)
);

-- Companion table required by Redline #3 (pure self-region window check):
-- check if ANY country row exists in the window before ever falling back.
CREATE INDEX IF NOT EXISTS idx_ga4_country_daily_prop_site_date
  ON ga4_country_daily_prop (site_id, date_prop);

CREATE TABLE IF NOT EXISTS ga4_key_events_daily_prop (
  site_id       TEXT NOT NULL,
  date_prop     TEXT NOT NULL,
  host_name     TEXT NOT NULL,
  channel_group TEXT NOT NULL DEFAULT '',
  source        TEXT NOT NULL DEFAULT '',
  landing_page  TEXT NOT NULL DEFAULT '',             -- attribute conversions to session entry path
  event_name    TEXT NOT NULL,                        -- mapped via external events.config.json
  event_count   INTEGER NOT NULL DEFAULT 0 CHECK (event_count >= 0),
  conversions   INTEGER NOT NULL DEFAULT 0 CHECK (conversions >= 0),
  data_state    TEXT    NOT NULL DEFAULT 'preliminary' CHECK (data_state IN ('preliminary', 'settled')),
  synced_at_utc TEXT    NOT NULL,
  PRIMARY KEY (site_id, date_prop, host_name, channel_group, source, landing_page, event_name)
);

-- ---------------------------------------------------------------------------
-- 3. First-Party Server-Side Aggregated Lead Attribution (Optional Adapter)
--    Strictly zero PII: no email, name, phone, raw message, or raw IP.
--    Fed by same-origin HttpOnly first-touch / last-touch cookies + hidden fields.
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS lead_attribution_agg (
  site_id         TEXT NOT NULL,
  date_utc        TEXT NOT NULL,                      -- YYYY-MM-DD in UTC
  ft_landing_page TEXT NOT NULL DEFAULT '',           -- immutable first-touch landing path
  ft_referrer     TEXT NOT NULL DEFAULT '',           -- first-touch referrer domain only (no query/PII)
  lt_landing_page TEXT NOT NULL DEFAULT '',           -- last-touch landing path
  utm_source      TEXT NOT NULL DEFAULT '',           -- attributed touchpoint UTM (prefer first-touch or split ft/lt as needed)
  utm_medium      TEXT NOT NULL DEFAULT '',
  utm_campaign    TEXT NOT NULL DEFAULT '',
  lead_type       TEXT NOT NULL DEFAULT 'primary',    -- primary | non_target | support (via events.config.json)
  lead_count      INTEGER NOT NULL DEFAULT 0 CHECK (lead_count >= 0),
  submit_2xx_count INTEGER NOT NULL DEFAULT 0 CHECK (submit_2xx_count >= 0), -- generic backend 2xx form/lead submits
  data_state      TEXT    NOT NULL DEFAULT 'preliminary' CHECK (data_state IN ('preliminary', 'settled')),
  synced_at_utc   TEXT    NOT NULL,
  PRIMARY KEY (site_id, date_utc, ft_landing_page, ft_referrer, lt_landing_page, utm_source, utm_medium, utm_campaign, lead_type)
);

-- ---------------------------------------------------------------------------
-- 4. Origin Access Logs (VPS Nginx/Caddy) — UTC dates
--    24h rotating-salt hashing, offline ASN lookup, and 6-level cleaning MUST
--    run in remote VPS memory; only anonymized aggregate counts cross SSH.
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS vps_log_daily_utc (
  site_id                      TEXT NOT NULL,
  date_utc                     TEXT NOT NULL,         -- YYYY-MM-DD in UTC (%z normalized)
  total_requests               INTEGER NOT NULL DEFAULT 0 CHECK (total_requests >= 0),
  human_requests               INTEGER NOT NULL DEFAULT 0 CHECK (human_requests >= 0),
  human_page_views             INTEGER NOT NULL DEFAULT 0 CHECK (human_page_views >= 0), -- GET + 200/304, no protocol .txt
  human_unique_salted_ips      INTEGER NOT NULL DEFAULT 0 CHECK (human_unique_salted_ips >= 0),
  search_bot_requests          INTEGER NOT NULL DEFAULT 0 CHECK (search_bot_requests >= 0),
  ai_bot_requests              INTEGER NOT NULL DEFAULT 0 CHECK (ai_bot_requests >= 0),
  compliance_scanner_requests  INTEGER NOT NULL DEFAULT 0 CHECK (compliance_scanner_requests >= 0),
  self_qa_requests             INTEGER NOT NULL DEFAULT 0 CHECK (self_qa_requests >= 0),
  tool_requests                INTEGER NOT NULL DEFAULT 0 CHECK (tool_requests >= 0),
  datacenter_suspected_requests INTEGER NOT NULL DEFAULT 0 CHECK (datacenter_suspected_requests >= 0), -- offline ASN flag
  spoofed_requests             INTEGER NOT NULL DEFAULT 0 CHECK (spoofed_requests >= 0),
  scanner_requests             INTEGER NOT NULL DEFAULT 0 CHECK (scanner_requests >= 0),
  static_requests              INTEGER NOT NULL DEFAULT 0 CHECK (static_requests >= 0),
  status_403                   INTEGER NOT NULL DEFAULT 0 CHECK (status_403 >= 0),
  status_404                   INTEGER NOT NULL DEFAULT 0 CHECK (status_404 >= 0),
  status_429                   INTEGER NOT NULL DEFAULT 0 CHECK (status_429 >= 0),
  status_5xx                   INTEGER NOT NULL DEFAULT 0 CHECK (status_5xx >= 0),
  clean_ratio_pct              REAL    NOT NULL DEFAULT 0 CHECK (clean_ratio_pct >= 0 AND clean_ratio_pct <= 100),
  noise_ratio_pct              REAL    NOT NULL DEFAULT 0 CHECK (noise_ratio_pct >= 0 AND noise_ratio_pct <= 100),
  data_state                   TEXT    NOT NULL DEFAULT 'preliminary' CHECK (data_state IN ('preliminary', 'settled')),
  synced_at_utc                TEXT    NOT NULL,
  PRIMARY KEY (site_id, date_utc)
);

CREATE TABLE IF NOT EXISTS dedup_window (
  site_id                TEXT NOT NULL,
  start_date_utc         TEXT NOT NULL,               -- match BOTH start & end before returning
  end_date_utc           TEXT NOT NULL,
  unique_visitors_salted INTEGER NOT NULL DEFAULT 0 CHECK (unique_visitors_salted >= 0),
  salt_policy            TEXT NOT NULL DEFAULT 'ephemeral_24h_truncated_sha256',
  data_state             TEXT NOT NULL DEFAULT 'preliminary' CHECK (data_state IN ('preliminary', 'settled')),
  synced_at_utc          TEXT NOT NULL,
  PRIMARY KEY (site_id, start_date_utc, end_date_utc)
);

-- ---------------------------------------------------------------------------
-- 5. CDN Edge / WAF / Web Analytics RUM (Optional Adapter, e.g. Cloudflare)
--    Partition snapshots by `zone_label` — NEVER prune with a global LIMIT.
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS cf_edge_daily (
  zone_label         TEXT NOT NULL,
  date_utc           TEXT NOT NULL,                   -- YYYY-MM-DD in UTC
  requests           INTEGER NOT NULL DEFAULT 0 CHECK (requests >= 0),
  cached_requests    INTEGER NOT NULL DEFAULT 0 CHECK (cached_requests >= 0),
  bytes              INTEGER NOT NULL DEFAULT 0 CHECK (bytes >= 0),
  cached_bytes       INTEGER NOT NULL DEFAULT 0 CHECK (cached_bytes >= 0),
  page_views         INTEGER NOT NULL DEFAULT 0 CHECK (page_views >= 0),
  uniques            INTEGER NOT NULL DEFAULT 0 CHECK (uniques >= 0),
  threats            INTEGER NOT NULL DEFAULT 0 CHECK (threats >= 0),
  status_403         INTEGER NOT NULL DEFAULT 0 CHECK (status_403 >= 0),
  status_404         INTEGER NOT NULL DEFAULT 0 CHECK (status_404 >= 0),
  status_429         INTEGER NOT NULL DEFAULT 0 CHECK (status_429 >= 0),
  status_5xx         INTEGER NOT NULL DEFAULT 0 CHECK (status_5xx >= 0),
  status_map_json    TEXT    NOT NULL DEFAULT '{}' CHECK (json_valid(status_map_json)),   -- assert sum(values) == requests before insert
  top_countries_json TEXT    NOT NULL DEFAULT '[]' CHECK (json_valid(top_countries_json)),
  data_state         TEXT    NOT NULL DEFAULT 'preliminary' CHECK (data_state IN ('preliminary', 'settled')),
  synced_at_utc      TEXT    NOT NULL,
  PRIMARY KEY (zone_label, date_utc)
);

CREATE TABLE IF NOT EXISTS cf_cache_snapshot (
  id              INTEGER PRIMARY KEY AUTOINCREMENT,
  zone_label      TEXT NOT NULL,
  captured_at_utc TEXT NOT NULL,
  payload_json    TEXT NOT NULL CHECK (json_valid(payload_json))
);

-- Enforces efficient per-zone pruning: keep latest N rows WHERE zone_label = ?
CREATE INDEX IF NOT EXISTS idx_cf_cache_snapshot_zone_time
  ON cf_cache_snapshot (zone_label, captured_at_utc DESC);

CREATE TABLE IF NOT EXISTS cf_rum_daily (
  zone_label      TEXT NOT NULL,
  date_utc        TEXT NOT NULL,
  country         TEXT NOT NULL DEFAULT 'UNKNOWN',    -- normalized ISO-2 uppercase
  page_loads      INTEGER NOT NULL DEFAULT 0 CHECK (page_loads >= 0),
  visits          INTEGER NOT NULL DEFAULT 0 CHECK (visits >= 0),
  sample_interval REAL    NOT NULL DEFAULT 1 CHECK (sample_interval >= 1), -- >1 indicates ABR sampling
  data_state      TEXT    NOT NULL DEFAULT 'preliminary' CHECK (data_state IN ('preliminary', 'settled')),
  synced_at_utc   TEXT    NOT NULL,
  PRIMARY KEY (zone_label, date_utc, country)
);

-- ---------------------------------------------------------------------------
-- 6. Sync Audit & API Quota Telemetry
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS sync_runs (
  id              INTEGER PRIMARY KEY AUTOINCREMENT,
  site_id         TEXT NOT NULL,
  source          TEXT NOT NULL,                      -- ga4 | gsc | origin | cloudflare | leads
  started_at_utc  TEXT NOT NULL,
  finished_at_utc TEXT,
  status          TEXT NOT NULL CHECK (status IN ('ok', 'skipped', 'error')),
  days            INTEGER NOT NULL DEFAULT 0 CHECK (days >= 0),
  rows_written    INTEGER NOT NULL DEFAULT 0 CHECK (rows_written >= 0),
  quota_remaining INTEGER CHECK (quota_remaining IS NULL OR quota_remaining >= 0), -- e.g. GA4 returnPropertyQuota tokens remaining
  error_message   TEXT
);

CREATE INDEX IF NOT EXISTS idx_sync_runs_site_source_time
  ON sync_runs (site_id, source, started_at_utc DESC);
