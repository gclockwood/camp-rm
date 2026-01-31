# CampRM

Camp-based nonprofits rely heavily on camp registration data to help manage their programming and fundraising efforts.
Many camp registration platforms do not provide a way to easily access this data, making it difficult for nonprofits to
 manage their communities. CampRM aims to solve this problem by providing a platform to ingest and analyze registration data,
making it available in a highly explorable and exportable format.

Originally built for use with Clubspot, CampRM is open source and available for anyone to fork. 

## Stack

This project was built to be lightweight and extensible:

- **Framework**: SvelteKit (Svelte 5)
- **Runtime**: Bun
- **Database**: Neon PostgreSQL with Drizzle ORM
- **Authentication**: Better Auth (SQLite for auth tables)
- **Styling**: Tailwind CSS v4
- **Type Safety**: TypeScript

## Database Setup

1. Create a Neon database at [console.neon.tech](https://console.neon.tech)
2. Copy `.env.example` to `.env`:
   ```bash
   cp .env.example .env
   ```
3. Add your Neon database URL to `.env`:
   ```
   DATABASE_URL=postgresql://user:password@host/database
   ```
4. Push your schema to the database:
   ```bash
   bun run drizzle-kit push
   ```

### Database Commands

```bash
bun run drizzle-kit push       # Push schema changes directly to database
bun run drizzle-kit generate   # Generate migration files
bun run drizzle-kit migrate    # Apply migrations
bun run drizzle-kit studio     # Open Drizzle Studio (database GUI)
```

## Developing

Once you've created a project and installed dependencies with `npm install` (or `pnpm install` or `yarn`), start a development server:

```sh
bun run dev 

# or start the server and open the app in a new browser tab
bun run dev -- --open
```

## Building

To create a production version of your app:

```sh
bun run build
```

You can preview the production build with `bun run preview`.

> To deploy your app, you may need to install an [adapter](https://svelte.dev/docs/kit/adapters) for your target environment.
