# Dirt Town Map Makers

Unofficial community forum for Dirt Town map makers: bug reports, suggestions and a how-to wiki for the map editor. No account needed.

## Setup (once)
1. In Supabase, open **SQL Editor → New query**, paste all of `setup.sql`, click **Run**. This creates the tables and the starting guides.
2. Put your Supabase **Project URL** and **anon public key** in `config.js` (never the service_role key).
3. GitHub repo **Settings → Pages**: Source = *Deploy from a branch*, Branch = `main`, folder `/ (root)`, Save.

## Editing guides
Click **Unlock editing** on the How-to page. The crew password unlocks guide editing and lets you delete or close any post. It's a light lock, not real security: anyone can read it in the page code.
