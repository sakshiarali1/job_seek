---
name: update-status
description: Update or change the status of a job application in this JobSeek workspace and regenerate tracker.md. Use when the user says things like "I applied to X", "I got an interview", "screening call with", "rejected by", "got an offer", "accepted the offer", "withdraw my application", "mark as ghosted", logs a follow-up or next action, asks to refresh or rebuild the tracker, or asks to check email for recruiter replies.
---

# update-status

Updates `status.json` in an application folder and regenerates `tracker.md`. Read `CLAUDE.md` for the schema and status values. Do not edit `CLAUDE.md` or `profile/profile.md`.

## Usage
```
/update-status <company> [role] <status> [note]
/update-status refresh
/update-status check-email
```
The user may also say it in plain words ("I got an interview with Acme for the analyst role"). Pull out the company, role, status and note from what they say.

## Allowed statuses
`lead`, `prepared`, `applied`, `screening`, `interview`, `offer`, `accepted`, `rejected`, `withdrawn`, `ghosted`

Map common wording to these: "phone screen" / "recruiter call" / "HR round" → `screening`; "technical round" / "onsite" / "final round" → `interview`; "turned down" / "not moving forward" → `rejected`; "pulled out" → `withdrawn`; "no response" → `ghosted`. If the status is still not one of the allowed values, show the list and ask. Do not write a status that is not on the list.

## Mode 1: update one application

1. **Find the folder.** List `applications/*/*/status.json`. Match the company against the company folder slug and the `company` field (case-insensitive, ignoring punctuation and suffixes such as Inc/Ltd/Pvt; partial matches are fine). If a role is given, match it against the role slug and the `role` field.
   - Exactly one match: use it.
   - Several matches (or a company with several roles and no role given): list them (company, role, date, current status) and ask which one. Do not guess.
   - No match: say so, list the closest folders, and offer `/new-application`.
2. **Check the transition.** Moving backwards (for example `interview` → `applied`) or out of a terminal state (`accepted`, `rejected`, `withdrawn`, `ghosted`) is allowed, but confirm with the user first. Setting the same status again just adds a history note.
3. **Update `status.json`:**
   - `status` = the new status.
   - `applied_on`: when moving to `applied`, set it to today (or to the date the user gives) if it is empty. Do not overwrite an existing `applied_on` unless the user asks.
   - `next_action` / `next_action_date`: use what the user says. Otherwise suggest these defaults and tell the user what was set:

     | New status | next_action | next_action_date |
     |---|---|---|
     | `prepared` | Submit the application (apply-assistant, then the user submits) | today + 2 days |
     | `applied` | Follow up with recruiter if no reply | applied_on + 7 days |
     | `screening` | Prepare for screening call; research company | the call date if known, else today + 2 days |
     | `interview` | Send thank-you email within 24h of the interview | interview date + 1 day (today + 1 day if unknown) |
     | `offer` | Review offer, compare with profile salary targets, reply | offer deadline if known, else today + 3 days |
     | `accepted` / `rejected` / `withdrawn` / `ghosted` | "" (empty) | "" (empty) |
   - `history`: append `{ "date": "<today>", "status": "<new status>", "note": "<note or a short description>" }`. Never delete or rewrite earlier history entries.
   - Keep every other field and the 2-space JSON formatting. Write it as UTF-8.
4. For `screening` / `interview` / `offer` / `rejected`, also add a dated line to `notes.md` (under **Interview log** or **Follow-ups**) when the user gives details such as interviewer names, a date, questions asked or feedback.
5. **Regenerate the tracker**, from the workspace root:
   ```bash
   node scripts/build_tracker.mjs
   ```
6. **Report** the old status → new status, the next action and date, and the summary counts. Repeat any `WARNING: Ghosted candidate` lines the script printed (see Stale check).

## Mode 2: `refresh`
Run only the build script (step 5 above) and show the summary counts and any warnings. Do not change any `status.json`.

## Mode 3: `check-email`
Look through Gmail for replies about the user's applications. **Read only: propose changes, do not write them until the user confirms.**

1. Collect every application from `applications/*/*/status.json` whose status is not `accepted`, `rejected`, `withdrawn` or `ghosted`. For each, note the company name, a likely email domain (from `url` or the company name), the role and `applied_on`.
2. Search Gmail with the Gmail MCP `search_threads` tool. Use one query per company, or a few combined with `OR`, limited to messages since the earliest `applied_on` (or the last 60 days), for example:
   `(from:acme.com OR "Acme Analytics") newer_than:60d`
   Add the role title or words like `application`, `interview`, `offer`, `unfortunately` if the results are noisy. Leave out newsletters, job alerts and marketing mail. Use `get_thread` only when the snippet is not enough to tell what the email means.
3. Summarise what was found as a table: company, role, email date, sender, a one-line gist, the **proposed** status (and next_action/date, e.g. an interview date from the email), and how confident you are.
4. Ask the user to confirm, edit or skip each proposal. Only after they confirm, apply each change with Mode 1 (append history with a note like `From email 2026-11-12: "Interview invite from recruiter"`), then regenerate the tracker once.
5. Do not reply to, label, archive, trash or otherwise change any email unless the user asks for that separately.

## Stale check (all modes)
After regenerating, find applications with status `applied` where both `applied_on` and the latest `history` date are more than 30 days before today. The build script prints these as `WARNING: Ghosted candidate ...`. List them and ask whether to mark each one `ghosted` (CLAUDE.md: mark `ghosted` after 30 days with no response). Do not change them without confirmation.

## Rules
- `status.json` is the source of truth. Never edit `tracker.md` by hand. Always regenerate it with the script after any change.
- Dates are ISO `yyyy-mm-dd`. "Today" is the current date.
- Never submit applications or send emails as part of this skill.
