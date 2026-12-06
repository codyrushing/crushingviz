-- Restore the composite primary key. This requires no NULLs in country_id or
-- admin1_id (Postgres enforces NOT NULL on primary key columns) — delete or
-- backfill any NULL-geography rows first, or the ADD PRIMARY KEY fails.
ALTER TABLE acled_weekly_agg DROP CONSTRAINT IF EXISTS acled_weekly_agg_unique_key;

ALTER TABLE acled_weekly_agg
    ADD PRIMARY KEY (
        week, region_id, country_id, admin1_id,
        disorder_type, event_type, sub_event_type
    );
