# SuuqOnline

- Version: v1.0 · Level: 3 Shared app · Updated: 2026-12-01
- File: `index.html` · Working style: Pair · Git: local

## Idea and users

SuuqOnline is a single-file e-commerce storefront and admin operations console connected to Supabase (PostgreSQL, Auth, and Row-Level Security).

- **Customers (Public / Anon):** Browse products, filter by category, search, manage cart, place orders with local payment options (ZAAD, eDahab, EVC Plus, Cash on Delivery), and track order status.
- **Admins (Authenticated via Supabase Auth):** Sign in with email and password, monitor revenue/order/inventory KPIs, create and delete products, and update order statuses.

## Main journey

1. Configure Supabase Project URL and public anon key in `#/settings` (or preconfigure in `CONFIG`).
2. Customer browses `#/shop`, filters/searches products, and adds items to cart.
3. Customer opens `#/cart`, adjusts quantities, completes checkout form, and submits the order to Supabase `orders`.
4. Customer tracks submitted orders on `#/orders`.
5. Admin signs in at `#/login` via Supabase Auth, reviews KPIs on `#/admin`, manages catalog in `#/admin/products`, and updates order statuses in `#/admin/orders`.

## Screens and routes

| Screen           | Hash route        | Roles         |
| ---------------- | ----------------- | ------------- |
| Storefront       | `#/shop`          | Public, Admin |
| Cart & Checkout  | `#/cart`          | Public, Admin |
| Orders           | `#/orders`        | Public, Admin |
| Admin Login      | `#/login`         | Public, Admin |
| Admin Dashboard  | `#/admin`         | Admin         |
| Manage Products  | `#/admin/products`| Admin         |
| Manage Orders    | `#/admin/orders`  | Admin         |
| Backend Settings | `#/settings`      | Public, Admin |
| Self-Tests       | `#/__tests`       | Public, Admin |

## Data model

| Entity  | Fields (type) | Notes |
| ------- | ------------- | ----- |
| Product | `id` (uuid), `name` (text), `category` (enum), `price_cents` (int), `stock` (int), `description` (text), `image_url` (text), `created_at` (timestamptz), `updated_at` (timestamptz) | Money stored in integer USD cents |
| Order   | `id` (uuid), `customer_name` (text), `customer_phone` (text), `customer_address` (text), `payment_method` (enum), `items` (jsonb), `subtotal_cents` (int), `total_cents` (int), `status` (enum), `created_at` (timestamptz), `updated_at` (timestamptz) | Public insert (`pending`), authenticated status updates |

## Key figures

| Figure         | Formula                                                               | Period   |
| -------------- | --------------------------------------------------------------------- | -------- |
| Total Revenue  | Sum of `order.total_cents` where `order.status !== 'cancelled'`       | All time |
| Total Orders   | Count of all orders                                                   | All time |
| Pending Orders | Count of orders where `order.status === 'pending'`                    | Current  |
| Low Stock      | Count of products where `product.stock <= CONFIG.LOW_STOCK_THRESHOLD` | Current  |

## Features

| ID  | Feature | Status | Version |
| --- | ------- | ------ | ------- |
| F01 | Single-file shell, light/dark theme, responsive drawer/sidebar, keyboard nav | Done | v1.0 |
| F02 | Storefront search, category filters, URL query state, add-to-cart | Done | v1.0 |
| F03 | Cart quantity controls, integer-cent totals, checkout validation & order submission | Done | v1.0 |
| F04 | Customer orders tracking view with status badges and search | Done | v1.0 |
| F05 | Real Supabase Auth login/logout/refresh & protected admin views | Done | v1.0 |
| F06 | Admin dashboard KPIs, inline SVG charts, recent orders table | Done | v1.0 |
| F07 | Admin product creation & deletion with confirmation modal | Done | v1.0 |
| F08 | Admin order status workflow (`pending`, `confirmed`, `shipped`, `delivered`, `cancelled`) | Done | v1.0 |
| F09 | Supabase Settings view, live connection health check, offline/error retry | Done | v1.0 |
| F10 | Built-in `SCHEMAS` & `SERVICE` self-tests at `#/__tests` | Done | v1.0 |

## Decisions

| Date       | Decision | Reason |
| ---------- | -------- | ------ |
| 2026-12-01 | Direct Supabase REST & Auth `fetch` client (no external CDN SDK) | Zero external dependencies (Playbook Rule 7), works strictly offline-safe with tight CSP and no SRI breakage |
| 2026-12-01 | Integer cents (`price_cents`, `subtotal_cents`, `total_cents`) across DB and UI | Prevents floating-point rounding bugs on currency |
| 2026-12-01 | Real Supabase Auth (`POST /auth/v1/token`) + PostgreSQL RLS | Enforces real backend authorization on product mutations and order updates |

## Versions

| Version | Date       | Changes |
| ------- | ---------- | ------- |
| v1.0    | 2026-12-01 | Initial Level 3 single-file SuuqOnline release with Supabase REST/Auth & RLS |
