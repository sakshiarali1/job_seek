# JobSeek

A Claude Code workspace that runs your job search. It finds matching jobs, tailors your CV and cover letter for each one, fills in application forms in the browser, and tracks every application. **You always click the final Submit yourself.**

Works on Windows, macOS and Linux.

## What's inside

| Piece | Type | What it does |
|---|---|---|
| `job-scout` | agent | Searches Indeed (if connected) and the web for jobs that match your profile, scores each one out of 100, and adds the best to `leads/leads.md` |
| `cv-tailor` | agent | Turns leads into application folders: fetches the job description and writes a keyword-matched CV (`cv.typ` → `cv.pdf`) plus an ATS report |
| `apply-assistant` | agent | Opens the application form, fills it from your profile, uploads the CV, writes a cover letter if there's a field for one, and **stops before Submit** |
| `/new-application` | skill | Creates one application folder from a lead, URL or pasted job description |
| `/optimize-cv` | skill | Tailors the CV for one application folder |
| `/update-status` | skill | Records progress (applied, interview, offer, rejected…), rebuilds the tracker, and can check Gmail for recruiter replies |
| `/resume-ats-optimizer` | skill | ATS compatibility and keyword analysis of a CV |

CVs and cover letters are written in [Typst](https://typst.app) and compile to clean, single-column, ATS-friendly PDFs. **The tailoring never invents experience.** It only selects, reorders and rephrases what's in your master CV.

## Requirements

- [Claude Code](https://docs.claude.com/en/docs/claude-code) (CLI, VS Code or JetBrains extension, or desktop app)
- **Typst** to build PDFs
- **Node.js 18+** for the tracker scripts and the browser automation
- Optional: the Indeed and Gmail connectors in Claude, and Google Chrome

### Install

| | Windows | macOS | Linux |
|---|---|---|---|
| Typst | `winget install --id Typst.Typst` | `brew install typst` | `cargo install --locked typst-cli`, or your distro's package, or a binary from [GitHub releases](https://github.com/typst/typst/releases) |
| Node.js | `winget install OpenJS.NodeJS.LTS` | `brew install node` | your distro's package or [nodejs.org](https://nodejs.org) |

Restart your terminal (or editor) afterwards so both are on your PATH. Check with `typst --version` and `node --version`.

### Browser automation (Playwright)

`.mcp.json` registers the [Playwright MCP server](https://github.com/microsoft/playwright-mcp), which opens a visible browser that Claude fills in while you watch.

- **macOS / Linux:** works as shipped.
- **Windows:** `npx` needs a `cmd /c` wrapper. Change `.mcp.json` to:
  ```json
  { "mcpServers": { "playwright": { "command": "cmd", "args": ["/c", "npx", "-y", "@playwright/mcp@latest"] } } }
  ```
- Add `"--browser", "chrome"` to the args to use your installed Chrome instead of Playwright's bundled Chromium. If you use Chromium, run `npx playwright install chromium` once.
- Restart Claude Code and approve the `playwright` server when asked.

## Quick start

1. **Add your CV.** Put it (PDF or DOCX) in `profile/original/`, then tell Claude:
   > fill my profile and master CV from my CV
   This fills in `profile/profile.md` and `cv/master.typ`. Review both. `master.typ` must contain *everything* (all roles, projects, numbers), because tailored CVs can only use what's in it.
2. **Set your targets** in `profile/profile.md`: job types, roles, countries, language preference, company preference, deal-breakers and standard form answers. Every agent reads it.
3. **Find jobs:** "find me jobs" runs `job-scout`, and the results land in `leads/leads.md`.
4. **Tailor:** "tailor CVs for all new leads" runs `cv-tailor`, which creates `applications/<company>/<date>_<role>/` with `cv.pdf`.
5. **Apply:** "apply to <company>" runs `apply-assistant`. When a CAPTCHA or login appears, you handle it and type `done`. Review the form, click **Submit**, then type `submitted`.
6. **Track:** `/update-status <company> interview`, or `/update-status check-email`. See `tracker.md` and `applications/links.md`.

## Folder layout

```
CLAUDE.md                 rules every Claude session follows in this workspace
profile/profile.md        your targets, skills, deal-breakers, standard answers
profile/original/         your original CV (never modified)
cv/template.typ           CV + cover-letter layout (fonts and accent colour at the top)
cv/master.typ             your complete master CV, the single source of truth
applications/<company>/<date>_<role>/
    job.md  cv.typ  cv.pdf  cover-letter.pdf  notes.md  status.json  apply-link.md
leads/leads.md            jobs found, not applied to yet
tracker.md                all applications (auto-generated)
scripts/                  build_tracker.mjs, build_links.mjs (plain Node, no packages)
.claude/agents, .claude/skills
```

## Privacy

`.gitignore` keeps your personal data out of git: your original CV, application folders, built PDFs and browser logs. `profile/profile.md`, `cv/master.typ`, `leads/leads.md` and `tracker.md` are **tracked as empty templates**. If your fork is public, don't commit your filled-in versions. After you start using it, run:

```bash
git update-index --skip-worktree profile/profile.md cv/master.typ leads/leads.md tracker.md
```

## Ground rules (in CLAUDE.md)

- Never invent experience, skills, dates or numbers.
- Never click the final Submit. You do.
- Never put personal details into web searches.
- Job sites change often, and some forbid automated applying. Use automation responsibly and review everything before you submit.
