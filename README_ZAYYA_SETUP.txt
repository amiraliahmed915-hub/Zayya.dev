ZAYYA WEBSITE - ADMIN + PROFILE + AI CHAT UPDATE

FILES
- index.html
- script.js
- api/chat.js
- MAKE_ZAYYA_ADMIN.sql

1) ADMIN DASHBOARD
The Clerk account is already identified by its user ID in MAKE_ZAYYA_ADMIN.sql.
Open Supabase Dashboard > SQL Editor > New query. Open MAKE_ZAYYA_ADMIN.sql,
copy all its contents into the SQL Editor, and press RUN once.
Then sign out and sign in again at https://zayya.vercel.app/ .
The Admin Dashboard button should appear after Supabase confirms the super_admin role.

2) ZAYYA AI CHAT
In Vercel, open the ZAYYA project > Settings > Environment Variables.
Add a variable named GEMINI_API_KEY and paste your Gemini API key as its value.
Do NOT put this secret key in script.js or index.html. Save it, then go to Deployments
and redeploy the latest deployment. The Vercel function must remain at api/chat.js.
The browser chat calls /api/chat. If the key is missing, the chat now shows the exact
configuration message instead of hiding the error.

3) PROFILE DESIGN
The Clerk account/profile window now uses ZAYYA's dark purple theme and responsive
Clerk layout for phones and desktop. Clerk still securely manages email and account settings.

4) GITHUB UPLOAD
Extract the ZIP. Upload/replace index.html and script.js in the repository root.
Upload the api folder so the final path is api/chat.js. Keep the existing Vercel project.
Commit changes and wait for deployment to finish.

IMPORTANT
- Do not upload a Clerk Secret Key or Gemini API key into GitHub.
- Keep the Supabase publishable key and Clerk publishable key in the frontend only.
- If the Admin Dashboard does not appear after running the SQL, sign out/in and check
  Supabase > Table Editor > admin_permissions for the owner row.
