// =====================================================================
// MASTER CV: PLACEHOLDER
// ---------------------------------------------------------------------
// Replace everything below with your real CV, or put your CV in
// profile/original/ and ask Claude to convert it into this file.
//
// Once filled in, EVERY fact in this file is the single source of truth for
// tailoring. /optimize-cv and cv-tailor may only select, reorder and
// rephrase what is written here. They must never add experience, skills,
// employers, dates, degrees or metrics that are not in this file.
//
// Keep it complete: include every role, project, bullet and number, even if
// it would not fit on one page. Tailored CVs choose a subset.
//
// Compile: typst compile cv/master.typ cv/build/master.pdf --root .
// =====================================================================

#import "template.typ": *

#show: cv.with(
  name: "YOUR NAME",
  title: "[Target Role / Headline]",
  contact: (
    "[City, Country]",
    "[you@example.com]",
    "[+00 00000 00000]",
    "[linkedin.com/in/your-handle]",
  ),
)

#section("Professional Summary")
#par("[Role] with [N] years of experience in [domain]. Skilled in [core skill 1], [core skill 2] and [core skill 3]. Known for [key strength or outcome]. Looking for [goal relevant to target roles].")

#section("Skills")
#skills((
  "[Category 1]": ("[Skill]", "[Skill]", "[Skill]"),
  "[Category 2]": ("[Tool]", "[Tool]"),
  "[Category 3]": ("[Skill]", "[Skill]"),
))

#section("Work Experience")
#entry(
  title: "[Job Title]",
  org: "[Company A]",
  location: "[City, Country]",
  dates: "MM/YYYY – Present",
  bullets: (
    "[Action verb] [what you did] using [tool/skill], resulting in [measurable outcome].",
    "[Action verb] [what you did] for [stakeholder/team], [scope].",
  ),
)
#entry(
  title: "[Job Title]",
  org: "[Company B]",
  location: "[City, Country]",
  dates: "MM/YYYY – MM/YYYY",
  bullets: (
    "[Action verb] [what you did], [outcome].",
  ),
)

#section("Education")
#entry(
  title: "[Degree]",
  org: "[University]",
  location: "[City, Country]",
  dates: "MM/YYYY – MM/YYYY",
  bullets: (
    "Grade: [grade]",
    "Coursework: [relevant courses].",
  ),
)

#section("Projects")
#entry(
  title: "[Project Name]",
  org: "[Context, e.g. Master's project / team / company]",
  dates: "MM/YYYY – MM/YYYY",
  bullets: (
    "[What the project does and your contribution].",
    "[Concrete result].",
  ),
)

#section("Languages")
#list(
  "[Language]: [CEFR level]",
)
