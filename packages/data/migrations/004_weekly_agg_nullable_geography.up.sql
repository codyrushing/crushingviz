-- Make acled_weekly_agg.country_id / admin1_id genuinely nullable.
--
-- Both columns were declared without NOT NULL, but they were also part of the
-- composite PRIMARY KEY — and Postgres implicitly applies NOT NULL to every
-- primary key column. Swap the PK for a UNIQUE constraint over the same
-- columns: UNIQUE treats NULLs as distinct, so rows whose source data has no
-- country/admin1 attribution can be stored with NULL foreign keys.
--
-- The DROP NOT NULLs are load-bearing, not cosmetic: Postgres keeps a PK
-- column's NOT NULL after the PK is dropped, and sqlc (which generates the Go
-- types from these migrations) cannot parse ALTER TABLE ... DROP CONSTRAINT
-- — it only sees these statements, so they are what teach both Postgres and
-- sqlc that the columns are nullable.
ALTER TABLE acled_weekly_agg DROP CONSTRAINT acled_weekly_agg_pkey;

ALTER TABLE acled_weekly_agg
    ADD CONSTRAINT acled_weekly_agg_unique_key UNIQUE (
        week, region_id, country_id, admin1_id,
        disorder_type, event_type, sub_event_type
    );

ALTER TABLE acled_weekly_agg ALTER COLUMN country_id DROP NOT NULL;
ALTER TABLE acled_weekly_agg ALTER COLUMN admin1_id DROP NOT NULL;
