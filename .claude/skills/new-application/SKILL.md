---
name: new-application
description: Start, add or create a new job application folder in this JobSeek workspace. Use when the user wants to apply to a job, start a new application, add a job, create an application from a job posting, or turn a lead from leads/leads.md into an application. Accepts a leads.md row or number, a job URL, an Indeed job id, or pasted job-description text.
---

# new-application

Creates `applications/<company-slug>/<yyyy-mm-dd>_<role-slug>/` with `job.md`, `notes.md` and `status.json` (status `lead`), marks the lead as created, and regenerates `tracker.md`.

Read `CLAUDE.md` (conventions) and `profile/profile.md` (the user's targets) first. Do not edit either file.

## Input

`/new-application <input>` where `<input>` is one of:

| Input | How to recognise it |
|---|---|
| Lead number or row | A number (the Nth data row of the table in `leads/leads.md`, counting from 1) or text matching a company/role in that table |
| Indeed job id | A bare alphanumeric job key (e.g. `a1b2c3d4e5f6a7b8`) or an Indeed URL containing `jk=<id>` / `/viewjob?jk=` |
| Job URL | Any other `http(s)://` link |
| Pasted JD | Multi-line text that reads like a job description |

If nothing is given, show the un-created rows in `leads/leads.md` (numbered) and ask which one to use.

## Steps

### 1. Get the full job description
- **Lead row**: read the row from `leads/leads.md` (Found, Company, Role, Location, Salary, Fit, Source, URL, Notes). Then fetch the full JD from its URL using the rules below. Keep the row's values as fallbacks.
- **Indeed job**: call the Indeed MCP tool `get_job_details` with the job id. Use its title, company, location, salary, description and URL.
- **Other URL**: fetch the page (WebFetch, or the web-fetch agent if WebFetch is not available) and extract the title, company, location, salary, deadline and the full JD text. If the page needs a login or fails, ask the user to paste the JD.
- **Pasted text**: use it as-is. Ask for the company and role only if they cannot be found in the text.

Keep the JD text complete. Do not summarise it or rewrite it.

### 2. Derive slugs and the folder name
- Slug rule (from CLAUDE.md): lowercase, ASCII only, non-alphanumerics become `-`, collapse repeated `-`, trim `-` at both ends. Transliterate accents (`é` → `e`). Examples: `Google India` → `google-india`, `Sr. Data Analyst` → `sr-data-analyst`.
- Drop legal suffixes from the company slug only when it makes it cleaner (`Acme Pvt. Ltd.` → `acme`). Keep the full name in the files.
- Keep the role slug reasonably short (drop req ids, locations and bracketed text such as "(Remote)").
- Folder date is today's date (`yyyy-mm-dd`).
- Folder: `applications/<company-slug>/<yyyy-mm-dd>_<role-slug>/`

### 3. Check for duplicates
List `applications/<company-slug>/*/` and also scan other company folders for `status.json` files whose `company` matches loosely. If a folder already exists with the same or a very similar role slug (or the same `url` in its `status.json`):
- Warn the user, show the existing folder with its status and date, and ask whether to continue (for example a re-application), open the existing one instead, or cancel.
- Never overwrite an existing folder. If the exact folder path exists (same day, same role), stop and ask.

### 4. Create the files

**`job.md`**: YAML frontmatter, then the full JD.
```markdown
---
company: "Acme Analytics"
role: "Data Analyst"
url: "https://..."
source: "indeed"          # indeed | linkedin | company-site | referral | other
location: "Bengaluru, India (Hybrid)"
salary: "INR 12-15 LPA"   # "" if not stated
deadline: ""              # yyyy-mm-dd, or "" if not stated
found_on: "2026-11-12"    # date the lead was found (leads.md "Found"), else today
---

# Data Analyst at Acme Analytics

<full job description text, keeping its headings and bullet lists>
```
Quote the string values. Use `""` for unknown values; never guess a salary or deadline.

**`notes.md`**:
```markdown
# Notes: <Role> at <Company>

## Contacts
- 

## Interview log
<!-- yyyy-mm-dd: stage, interviewer(s), questions asked, how it went -->

## Follow-ups
<!-- yyyy-mm-dd: what was sent, to whom, and what is next -->
```

**`status.json`** (schema from CLAUDE.md, UTF-8, 2-space indent):
```json
{
  "company": "Acme Analytics",
  "role": "Data Analyst",
  "status": "lead",
  "applied_on": null,
  "source": "indeed",
  "url": "https://...",
  "fit_score": 82,
  "next_action": "Tailor CV with /optimize-cv",
  "next_action_date": "<today>",
  "history": [
    { "date": "<today>", "status": "lead", "note": "Created from leads.md row 3" }
  ]
}
```
- `fit_score`: copy it from the lead's Fit column if there is one, otherwise `null` (`/optimize-cv` may fill it in).
- The history note says where it came from: `Created from leads.md row N`, `Created from Indeed job <id>`, `Created from URL`, or `Created from pasted JD`.

### 5. Mark the lead
If the input came from (or matches by URL or company+role) a row in `leads/leads.md`, edit that row's **Notes** cell to start with `→ created` followed by the folder path, for example `→ created applications/acme-analytics/2026-11-12_data-analyst/`. Keep any existing note text after it. Change only that cell and keep the table format intact.

### 6. Regenerate the tracker
From the workspace root:
```bash
node scripts/build_tracker.mjs
```
Check that the script reports the new application. Pass any WARNING lines it prints on to the user.

### 7. Report and offer the next step
Tell the user the folder path, company, role, location, salary, deadline (point out a deadline that is close), and any red flags compared with `profile/profile.md` deal-breakers. Then ask:

> Run `/optimize-cv applications/<company-slug>/<yyyy-mm-dd>_<role-slug>` now to tailor the CV for this job?

## Rules
- Do not create `cv.typ`, `cv.pdf` or `cover-letter.md` here. `/optimize-cv` does that.
- Do not apply to the job or submit anything.
- Do not put personal data from the profile into web searches or fetches.
- Always regenerate `tracker.md` after creating the folder.
