# ZAYYA website — Netlify upload package

## Included
- `index.html` — updated existing portfolio/site, with a ZAYYA 3D logo, animated code typing in Home, existing sections and existing admin UI.
- `assets/zayya-3d-logo.png` — generated 3D logo.
- `robots.txt` and `sitemap.xml` — basic search-engine discovery files.

## Before publishing: connect real authentication

The HTML uses Clerk for real account authentication and Supabase for database/admin data. The previous file had a value in the Clerk publishable-key slot that was not a valid publishable key. It has been removed from the public HTML; no Clerk secret key should ever be placed in browser code.

1. Create/open your Clerk application at https://dashboard.clerk.com/
2. In Clerk, enable **Email address** as a sign-in identifier.
3. Enable **Email verification code** (email OTP) as the email verification method. If the dashboard requires email verification and sign-in settings separately, enable the code option in both relevant places.
4. In Clerk, copy the **Publishable key** (`pk_test_...` for testing or `pk_live_...` for production).
5. Open `index.html`, find `const APP = {`, and replace `REPLACE_WITH_CLERK_PUBLISHABLE_KEY` with that publishable key.
6. The Supabase project URL and public publishable/anon key are retained in the config. The URL has been corrected to the project root (not `/rest/v1/`).
7. In Supabase, configure Clerk as a Third-Party Auth provider and use the SQL setup shown by the site's Admin Login → Setup required → Copy database SQL flow. Run it once in Supabase SQL Editor.
8. Sign up on the site, copy your Clerk user ID, then run the final `INSERT` statement from the generated SQL comment to grant your own account `super_admin`. Do not grant this role to anyone else.
9. Test sign-up, email OTP verification, sign-in, sign-out, and admin access before using the production domain.

**Important:** A real OTP cannot be completed by a static HTML file alone. It requires the Clerk dashboard application settings and a valid publishable key. Email delivery limits and policies are controlled by Clerk. Do not put a Clerk Secret Key or Supabase service-role key in `index.html`.

## Deploy to Netlify
1. Extract this ZIP.
2. Upload the contents of the `ZAYYA_WEBSITE` folder to your Netlify site's deploy area (the `index.html`, `assets` folder, `robots.txt`, and `sitemap.xml` must be at the site root).
3. After deploy, open `https://zayya.netlify.app/` and test on mobile and desktop.

## Google indexing
- In Google Search Console, add/verify `https://zayya.netlify.app/`.
- Submit `https://zayya.netlify.app/sitemap.xml`.
- Use URL Inspection for the home page and request indexing.
- Indexing is decided by Google and is not guaranteed immediately. Keep the page public, working, useful, and reachable; avoid blocking it with `noindex` or robots rules.
