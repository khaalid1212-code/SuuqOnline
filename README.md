# SuuqOnline

Single-file online shopping storefront and admin console built with plain HTML, CSS, and JavaScript (`index.html`), connected to a **Supabase** backend (PostgreSQL, Auth, and Row-Level Security).

## Files

- `index.html` — Complete single-file web application (no framework, no `npm`, no build step)
- `supabase_schema.sql` — PostgreSQL schema (`products`, `orders`) and Row-Level Security (RLS) policies
- `docs/APP.md` — Application specification, data model, features, and decisions

## Quick Start

1. **Set up Supabase Database & RLS**
   - Create a project in [Supabase](https://supabase.com).
   - Open **SQL Editor**, paste the contents of `supabase_schema.sql`, and run it.

2. **Create an Admin User**
   - In Supabase Dashboard, go to **Authentication → Users → Add user**.
   - Create an admin user with email and password (auto-confirm if testing immediately).

3. **Run SuuqOnline**
   - Double-click `index.html` (or serve the folder with any static server).
   - Open **Backend Settings** (`#/settings`).
   - Enter your **Supabase Project URL** and **public `anon` key** (from **Project Settings → Data API / API Keys**), then click **Save & Test Connection**.
   - Never enter or commit a `service_role` secret key.

4. **Sign in as Admin & Add Products**
   - Go to **Admin Login** (`#/login`) and sign in with your Supabase Auth email/password.
   - Add products in **Manage Products** (`#/admin/products`).
   - Browse `#/shop`, add items to `#/cart`, submit orders, track them in `#/orders`, and manage fulfillment in `#/admin` / `#/admin/orders`.

## Self-Tests

Open `#/__tests` in the browser to run the built-in unit test suite for `UTILS`, `SCHEMAS`, and `SERVICE`.
