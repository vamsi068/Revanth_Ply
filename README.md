# Revanth Ply — Official Web Application

Official Flutter Web application for **Revanth Ply** (*"Strong Sheets. Beautiful Spaces."*), backed by **Supabase** with a unified header and footer across all pages (`Home`, `About Us`, `Careers`, `Products`, `Manufacturing`, `Gallery`, `Price List`, and `Contact`).

## Live Deployment (GitHub Pages)
Automated deployment is configured in [`.github/workflows/deploy-pages.yml`](.github/workflows/deploy-pages.yml).

### One-Time GitHub Pages Setting
1. Open your GitHub repository → **Settings** → **Pages**.
2. Under **Build and deployment → Source**, change **Deploy from a branch** to **GitHub Actions**.
3. Push to `main` (or run **Actions → Deploy Revanth Ply to GitHub Pages → Run workflow**).

Your site will publish at: `https://vamsi068.github.io/Revanth_Ply/`

## Supabase Setup
Run [`supabase/schema.sql`](supabase/schema.sql) in your Supabase **SQL Editor** to create all tables, RLS policies, firewall constraints, anti-flood triggers, and seed data.

## Local Development
```bash
flutter pub get
flutter run -d chrome
```
