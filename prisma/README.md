# Database

Postgres on Neon, managed with Prisma 7. The schema follows
"ACUSA website — database schema diagram (v2)", with the changes below.
Nothing here is Neon-specific, so any Postgres 15+ will do.

## Setup

1. Copy `.env.example` to `.env` and fill in `DATABASE_URL` (pooled),
   `DIRECT_URL` (direct, for migrations) and the `BOOTSTRAP_ADMIN_*` values.
   Tip: make a Neon branch for development, so migrations are tried there
   before `main`.
2. `npm run db:deploy` applies the migrations.
3. `npm run db:seed` creates the first Super admin and prints their one-time
   setup code. It also adds the default homepage settings and social links.
   Running it again changes nothing.

| Script | What it does |
|---|---|
| `npm run db:migrate` | Make and apply a new migration in development (`prisma migrate dev`) |
| `npm run db:deploy` | Apply pending migrations (production, CI) |
| `npm run db:seed` | Seed (idempotent) |
| `npm run db:generate` | Regenerate the client into `lib/generated/prisma` (also runs on `npm install`) |
| `npm run db:studio` | Browse the data |

The app imports the client from `lib/db.ts` (server only). Helpers:

- `lib/permissions.ts`: the role × area access matrix
- `lib/site-settings.ts` and `lib/site-settings-schema.ts`: typed homepage settings
- `lib/activity-log.ts`: the append-only activity log
- `lib/approvals.ts`: the approval queue and its badge count

## Changes from the v2 diagram

| Where | Change | Why |
|---|---|---|
| `account_role` | + `payments_manager` | The Vice President and General Secretary add and remove payments viewers and reset their passwords. They don't see payments. The President is a `super_admin`. The Treasurer and Financial Secretary are `payments_viewer`. |
| `accounts` | + `access_ends_at`; `added_by` may be empty | The Figma "Access ends" field and the outgoing Media Head's 14 days of help. The first account has nobody who added it. |
| `resource_links`, `contacts` | + `status`, `created_by`, `submitted_at`, `reviewed_by`, `review_note` | Contributors' links and contacts wait for approval. Social links are Content admin and Super admin only. |
| `approval_queue` | + `resource_links`, `contacts` | As above |
| `leadership_terms` | `is_current` → `status` (`draft`, `scheduled`, `current`, `past`); + `end_outgoing_access`, `outgoing_media_head_days` | The "Start a new session" wizard saves drafts and schedules the handover. |
| `leaders` | + `matric_number` (never shown), + `admin_role`; `full_name` may be empty | The wizard collects matric numbers and website access per person, and copied roles start with empty names. |
| `feedback_messages` | `assigned_to → accounts` | Assign to an admin who can sign in and reply |
| `email_log` | Created now, minimal | `feedback_replies.email_log_id` needs it. Payments will add to it. |
| All tables | `created_at`; `updated_at` on editable rows | The inbox time, the 5-an-hour feedback limit, and "Edited [Time]" |
| `site_settings` | Keys: `hero`, `stats`, `homepage_sections`, `join_media` | From the Figma homepage and admin. v1's `utility_bar` and `ticker` aren't in the current design. |

## Hand-written SQL

Prisma can't express some of the schema, so the end of
`migrations/20261219000000_init/migration.sql` adds it by hand. `prisma migrate diff`
reports no drift with these in place, so later migrations won't drop them:

- CHECK constraints:
  - `price_kobo > 0` and `capacity > 0`
  - resource link URLs start with `https://`
  - albums are only `draft` or `published`
  - `size_bytes > 0`
  - a term's `ended_on` is not before its `started_on`
- Partial unique indexes: at most one `current` term, and at most one `draft` or `scheduled` term.
- `activity_log` is append-only: triggers reject UPDATE, DELETE and TRUNCATE.
- The `approval_queue` view, created with `security_invoker` so it respects row level security.
- Row level security is on for every table, with no policies. If a hosted Data API is ever switched on (Neon's `anonymous` and `authenticated` roles, or Supabase's `anon`), it sees nothing, and those roles' grants are revoked too. Prisma connects as the table owner, so RLS doesn't affect it.

File uploads need object storage, which Neon doesn't provide (for example Vercel Blob or Cloudflare R2). `files.storage_path` holds the key there.

When you add a table in a later migration, enable RLS on it in that
migration's SQL as well.
