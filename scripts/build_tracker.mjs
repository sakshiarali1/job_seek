#!/usr/bin/env node
// Regenerates tracker.md from applications/*/*/status.json.
// Cross-platform (Windows, macOS, Linux). Needs Node.js 18+ and no packages.
// Usage (from the workspace root): node scripts/build_tracker.mjs

import { readdirSync, readFileSync, writeFileSync, existsSync, statSync } from "node:fs";
import { join, dirname } from "node:path";
import { fileURLToPath } from "node:url";

const root = join(dirname(fileURLToPath(import.meta.url)), "..");
const appsDir = join(root, "applications");
const trackerPath = join(root, "tracker.md");

const TERMINAL = ["accepted", "rejected", "withdrawn", "ghosted"];
const INTERVIEWING = ["screening", "interview"];
const ISO = /^\d{4}-\d{2}-\d{2}$/;

const str = (v) => (v === null || v === undefined ? "" : String(v));
const cell = (t) => str(t).replace(/\|/g, "\\|").replace(/\r?\n/g, " ").trim();
const dirs = (p) => (existsSync(p) ? readdirSync(p).filter((n) => statSync(join(p, n)).isDirectory()) : []);

const rows = [];
const warnings = [];

for (const companySlug of dirs(appsDir)) {
  for (const folder of dirs(join(appsDir, companySlug))) {
    const statusPath = join(appsDir, companySlug, folder, "status.json");
    if (!existsSync(statusPath)) continue;
    const rel = `applications/${companySlug}/${folder}`;
    let data;
    try {
      data = JSON.parse(readFileSync(statusPath, "utf8").replace(/^﻿/, ""));
    } catch {
      warnings.push(`Skipped unreadable JSON: ${rel}/status.json`);
      continue;
    }
    const folderDate = (folder.match(/^(\d{4}-\d{2}-\d{2})_/) || [])[1] || "";
    const applied = str(data.applied_on);
    const status = str(data.status).toLowerCase();
    const company = str(data.company) || companySlug;
    const role = str(data.role) || folder.replace(/^\d{4}-\d{2}-\d{2}_/, "");

    rows.push({
      sortKey: applied || folderDate,
      company, role, applied, status,
      fit: str(data.fit_score),
      next: str(data.next_action),
      due: str(data.next_action_date),
      rel,
    });

    // Flag applied items with no update for more than 30 days (ghosted candidates).
    if (status === "applied" && ISO.test(applied)) {
      let last = new Date(applied);
      for (const h of Array.isArray(data.history) ? data.history : []) {
        if (ISO.test(str(h && h.date)) && new Date(h.date) > last) last = new Date(h.date);
      }
      const age = Math.floor((Date.now() - last.getTime()) / 86400000);
      if (age > 30) warnings.push(`Ghosted candidate (${age} days without update): ${company} / ${role} (${rel})`);
    }
  }
}

rows.sort((a, b) => (a.sortKey === b.sortKey ? a.company.localeCompare(b.company) : a.sortKey < b.sortKey ? 1 : -1));

const lines = [
  "# Application Tracker",
  "",
  "_Auto-generated from `applications/*/*/status.json`. Do not edit by hand. Use `/update-status`._",
  "",
  "| Company | Role | Applied | Status | Fit | Next action | Due | Folder |",
  "|---|---|---|---|---|---|---|---|",
];
for (const r of rows) {
  const link = `[${r.rel.slice("applications/".length)}](${r.rel}/)`;
  lines.push(`| ${[r.company, r.role, r.applied, r.status, r.fit, r.next, r.due].map(cell).join(" | ")} | ${link} |`);
}

const total = rows.length;
const active = rows.filter((r) => !TERMINAL.includes(r.status)).length;
const interviews = rows.filter((r) => INTERVIEWING.includes(r.status)).length;
const offers = rows.filter((r) => r.status === "offer").length;
lines.push("", "## Summary", `- Total: ${total}`, `- Active: ${active}`, `- Interviews: ${interviews}`, `- Offers: ${offers}`, "");

writeFileSync(trackerPath, lines.join("\n"), "utf8");
console.log(`tracker.md regenerated: ${total} application(s), ${active} active, ${interviews} interviewing, ${offers} offer(s).`);
for (const w of warnings) console.log(`WARNING: ${w}`);
