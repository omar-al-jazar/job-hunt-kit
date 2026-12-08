# Browser steps for the server scans (headless jobbrowser tools)

The `mcp__jobbrowser__*` tools drive a headless Chromium on your server. It loads the user's LinkedIn and Naukrigulf session from ~/.config/jobbrowser/state.json when that file exists (made by `scripts/server-scan/capture-login.mjs` on the Mac). Close the browser at the end of the run.

Never: type a password, OTP or verification code, solve a CAPTCHA, create an account, like/comment/react/message/connect on LinkedIn, or change any account setting. If a page asks for a login, OTP or CAPTCHA, stop that item and report it.

## A. Login check (once per run)
- Navigate to https://www.linkedin.com/feed/ . If it lands on a login/authwall page, write "LinkedIn signed out — run `node scripts/server-scan/capture-login.mjs` on the Mac" under Errors and skip step B.

## B. LinkedIn posts (only if signed in; keep it human-paced)
- For each query the scan prompt gives: navigate to `https://www.linkedin.com/search/results/content/?keywords=<url-encoded query>&datePosted=%22past-week%22` (relevance sort; never add sortBy). Never use Arabic keywords here (LinkedIn returns nothing for them with datePosted).
- Wait ~4 s, then with browser_evaluate scroll the page and every scrollable element to the bottom 5 times, 1.5 s apart, and return compact results: split `main.innerText` into posts on "Activity" / "منشور في سجل الأنشطة", keep posts that contain an email address, a role keyword and a target city, and return for each: age, emails, and ~150 characters around the role keyword. Read a promising post fully before scoring it.
- At most the number of queries the scan prompt lists, with 3–5 s between them.

## C. Naukrigulf — NOT used on the server (Akamai blocks headless browsers, tested 2026-10-29); kept for reference
- Open the list pages the scan prompt gives; read job cards with browser_evaluate (`a[href*="jid-"]`: title, company, years, city; the jid starts with DDMMYY = post date). Keep postings ≤ 3 weeks old.
- Open each kept job and read description, nationality and the apply button. "التقديم السهل" = Easy Apply: click it, and if a profile-update dialog appears choose "تخطي وقدّم" (skip and apply), then confirm the applied message. "قدّم" may redirect to the employer's site: continue there only if it is a guest form (section D), otherwise skip.

## D. Guest application forms (no account)
Allowed hosts: apply.workable.com, *.whitecarrot.io, *.careers-page.com (Manatal), app.dover.com, attract.solvait.com, jobs.lever.co, boards.greenhouse.io / job-boards.greenhouse.io, jobs.ashbyhq.com, and similar employer forms that need no login.
- Fill only from cv.md and modes/_profile.md: first name and last name from cv.md, email YOUR_EMAIL@gmail.com, phone +966552104213, nationality Egypt, location Riyadh, LinkedIn https://linkedin.com/in/omar-barakat, notice period immediate, current salary SAR 4,500, expected salary as the scan prompt says, "authorized to work without sponsorship" = No (needs iqama transfer; say "valid transferable iqama, no release required" in free text), gender/disability: prefer not to say when offered, else Male / No.
- Upload the CV the scan prompt picks with browser_file_upload. Check the form shows exactly one file.
- Tick only consents marked mandatory; never marketing/SMS/WhatsApp opt-ins.
- If any required question can't be answered from those facts, stop and report it ("form skipped – missing answer: <question>").
- Read the whole filled form back (browser_snapshot) before the final Submit. After submitting, confirm a success/thank-you page; otherwise record FAILED.
- A submitted form counts toward the run's 5-application cap. Tracker row via = `Form (<host>)`.
