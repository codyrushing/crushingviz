import { join } from 'path';

// Root directory for persistent ACLED files (downloads and saved browser
// session). Defaults to this script's directory for local development; on Fly
// this points at the mounted volume (e.g. /data) so files survive between runs.
const DATA_DIR = process.env.ACLED_DATA_DIR || import.meta.dirname;

// Where downloaded weekly aggregate .xlsx files are written (gitignored).
// Only the latest file per region is kept.
export const DOWNLOADS_DIR = join(DATA_DIR, 'downloads');

// Saved Playwright browser session so the credential login only runs when the
// session is missing or expired.
export const AUTH_STATE_PATH = join(DATA_DIR, '.acled-auth.json');
