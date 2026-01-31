# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

CampRM is a platform for camp-based nonprofits to ingest and analyze camp registration data. Originally built for use with Clubspot, it provides a highly explorable and exportable interface for registration data that many camp platforms don't offer natively.

## Tech Stack

- **Framework**: SvelteKit (Svelte 5)
- **Runtime**: Bun
- **Database**: SQLite (via better-auth) + planned integration with Neon/PostgreSQL (Drizzle ORM)
- **Authentication**: Better Auth with email/password
- **Styling**: Tailwind CSS v4
- **CSV Processing**: PapaParse
- **Type Safety**: TypeScript (strict mode)

## Common Commands

### Development
```bash
bun run dev              # Start dev server
bun run dev -- --open    # Start dev server and open in browser
```

### Build & Preview
```bash
bun run build           # Production build
bun run preview         # Preview production build
```

### Type Checking
```bash
bun run check           # Type check all files
bun run check:watch     # Type check in watch mode
```

## Architecture

### Authentication System

Authentication is handled via Better Auth with a dual-setup:

- **Server-side** (`src/lib/auth.ts`): Configures Better Auth instance with SQLite database (`./db.sqlite`), email/password authentication, and SvelteKit cookies plugin
- **Client-side** (`src/lib/auth-client.ts`): Creates auth client with exported `signIn`, `signUp`, and `useSession` utilities
- **Request Hook** (`src/hooks.server.ts`): Intercepts all requests to attach session and user to `event.locals` for use in server routes and endpoints

Session data is available in:
- `event.locals.session` - Current session object
- `event.locals.user` - Current user object

### CSV Import System

The CSV import system uses a multi-stage processing pipeline:

1. **Parse**: CSV files are parsed using PapaParse (header detection enabled)
2. **Transform**: Rows are mapped to intermediate data structure with ID generation
3. **Relationship Resolution**: Parent/child relationships are resolved using in-memory Map
4. **Deduplication**: Records are deduplicated by key before insertion
5. **Transaction**: All inserts happen in a single database transaction

Reference implementation is in `src/lib/csv/parser.ts` (pseudocode/planning file).

CSV import endpoints:
- `POST /api/csv/import` - Upload and process CSV file (requires authentication)
- `GET /api/csv/status` - Check import job status

### API Routes

API endpoints follow SvelteKit's file-based routing in `src/routes/api/`:

- `/api/csv/import` - CSV file upload and processing
- `/api/csv/status` - Import status tracking
- `/api/people` - People resource CRUD operations
- `/api/people/[id]` - Individual person operations

All API routes should check for authentication via `locals.user` (set by hooks.server.ts).

### Database Strategy

The application uses a dual-database approach:

- **Authentication**: Better Auth's SQLite database (`./db.sqlite`) for auth tables
- **Application Data**: Neon PostgreSQL with Drizzle ORM

**Drizzle Setup:**
- Database client: `src/lib/db/index.ts` - exports `db` instance with schema
- Schema definitions: `src/lib/db/schema/index.ts` - export all tables from here
- Configuration: `drizzle.config.ts` - points to Neon via `DATABASE_URL` env var
- Migrations: Managed via drizzle-kit commands

**Database Commands:**
```bash
bun run drizzle-kit push       # Push schema changes directly
bun run drizzle-kit generate   # Generate migration files
bun run drizzle-kit migrate    # Apply migrations
bun run drizzle-kit studio     # Open Drizzle Studio GUI
```

**Primary Keys:**
The schema uses UUIDv7 for all primary keys instead of auto-incrementing integers. UUIDv7 provides:
- Time-ordered IDs (sortable like bigserial)
- Non-enumerable (safe for client-side exposure)
- Globally unique (no conflicts across tables or databases)
- 16 bytes per ID (2x size of bigserial, but acceptable trade-off)

**UUIDv7 Setup Required:**
Before pushing the schema, you need to enable UUIDv7 support in PostgreSQL:

**Option 1: Using pg_uuidv7 extension (Recommended)**
```sql
-- Run this SQL in your Neon database
CREATE EXTENSION IF NOT EXISTS pg_uuidv7;
```

For Neon, you can run this via their SQL Editor or using psql:
```bash
psql $DATABASE_URL -c "CREATE EXTENSION IF NOT EXISTS pg_uuidv7;"
```

**Option 2: Custom SQL Function (if pg_uuidv7 not available)**
If your PostgreSQL provider doesn't support pg_uuidv7, create this function:
```sql
CREATE OR REPLACE FUNCTION uuid_generate_v7()
RETURNS uuid
AS $$
DECLARE
  unix_ts_ms bytea;
  uuid_bytes bytea;
BEGIN
  unix_ts_ms = substring(int8send(floor(extract(epoch from clock_timestamp()) * 1000)::bigint) from 3);
  uuid_bytes = unix_ts_ms || gen_random_bytes(10);

  uuid_bytes = set_byte(uuid_bytes, 6, (get_byte(uuid_bytes, 6) & 15) | 112);
  uuid_bytes = set_byte(uuid_bytes, 8, (get_byte(uuid_bytes, 8) & 63) | 128);

  RETURN encode(uuid_bytes, 'hex')::uuid;
END
$$
LANGUAGE plpgsql
VOLATILE;
```

**Option 3: App-Level Generation (Alternative)**
If you prefer app-level generation, install the uuidv7 package and modify the schema:
```bash
bun add uuidv7
```

Then update schema to use `.$defaultFn()`:
```typescript
import { uuidv7 } from 'uuidv7';

export const parents = pgTable('parents', {
  id: uuid('id').$defaultFn(() => uuidv7()).primaryKey(),
  // ...
});
```

### Type Definitions

Global type augmentation in `src/app.d.ts`:
- `App.Locals` includes `session` and `user` from Better Auth
- SvelteKit path aliases: `$lib`, `$env/dynamic/private`, `$env/dynamic/public`, etc.

### Demo Routes

The project includes SvelteKit demo routes (`/sverdle`, `/about`) that can be removed when building out the actual application.

## Development Notes

### Environment Variables

Authentication baseURL is hardcoded to `http://localhost:3000` in `src/lib/auth-client.ts`. For production deployments, this should be moved to an environment variable.

### Email Verification

Email verification is currently disabled (`sendOnSignUp: false`). To enable:
1. Implement `sendVerificationEmail` function in `src/lib/auth.ts`
2. Set `sendOnSignUp: true`
3. Add email sending service (e.g., Resend, SendGrid)

### Password Reset

Password reset URLs are currently logged to console. For production:
1. Implement actual email sending in `sendResetPassword` callback
2. Configure email templates and delivery service

### Database Location

The SQLite database file is created at `./db.sqlite` in the project root. Ensure this is added to `.gitignore` and not committed to version control.