ZAYYA website files
===================

Upload these files preserving the folder structure:
- index.html
- script.js
- api/chat.js

Clerk and Supabase
------------------
Your Clerk publishable key, Supabase project URL, and Supabase publishable key are already placed in the APP configuration variables near the top of script.js. These are browser/client keys, not secret keys. Never put a Clerk Secret Key or Supabase service_role key in script.js.

Gemini AI key (secret)
---------------------
1. Open your Vercel project.
2. Go to Settings -> Environment Variables.
3. Add: GEMINI_API_KEY
4. Value: your Gemini API key (do not put it in index.html or script.js).
5. Select Production (and Preview/Development if needed), save.
6. Redeploy the project.

The chatbot calls /api/chat, and api/chat.js reads GEMINI_API_KEY on the server.
This package is configured for Vercel, not Netlify.
