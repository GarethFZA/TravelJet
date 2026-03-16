TravelJet - SaaS Travel Agency Admin & Billing (scaffold)

This repository contains a starter scaffold for TravelJet.

What's included:
- Supabase schema: `db/schema.sql`
- SQL views: `db/views.sql`
- React + Vite + Tailwind scaffold in `src/`
- Supabase auth integration (client-side)
- Stubs for Travelport and Sage integrations (implement as server-side background workers)

Next steps:
1. Run `npm install` and configure `.env` using `env.example`.
2. Apply the SQL (`db/schema.sql`, `db/views.sql`) to your Supabase project using the SQL editor or CLI.
3. Implement server-side background jobs for Travelport fetch and Sage invoice export (use Supabase Edge Functions or separate worker).
4. Create admin UI for user/group/security management and map `auth.users` records to `User` table with TenantId.

Security:
- Row Level Security templates are included; administrators must seed `User` mappings and configure policies for specific operations.

This scaffold is a minimal, opinionated starting point following the naming and multi-tenant rules provided.
