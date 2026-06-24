// =============================================================================
// CV TEMPLATE — single-column modern
// =============================================================================
// Build:
//   typst compile --input variant=full     template/cv.typ output/cv-full.pdf
//   typst compile --input variant=backend  template/cv.typ output/cv-backend.pdf
//   typst compile --input variant=fullstack template/cv.typ output/cv-fullstack.pdf
//   typst compile --input variant=ai       template/cv.typ output/cv-ai.pdf
//
// Or use the included build.py script which renders all variants in one go.
// =============================================================================

// ---------- Inputs ----------
#let variant = sys.inputs.at("variant", default: "full")
#let photo-mode = sys.inputs.at("photo", default: "auto")  // "auto" | "no"
#let data = yaml("/data/cv.yaml")

// ---------- Theme ----------
// Font fallback chain — Typst picks the first one that's installed locally.
// Recommended installs (CachyOS / Arch):
//   sudo pacman -S inter-font          # Inter (top pick)
//   sudo pacman -S ttf-ibm-plex        # IBM Plex (sans, serif, condensed, mono)
//   paru -S ttf-geist                  # Geist (AUR)
// DejaVu Sans is preinstalled on virtually every Linux system and acts as the
// safety net so the build never fails for missing fonts.
#let font-body = ("Inter", "IBM Plex Sans", "Geist", "DejaVu Sans")
#let font-head = font-body

#let color-ink     = rgb("#111827")  // near-black body
#let color-muted   = rgb("#6b7280")  // secondary metadata
#let color-accent  = rgb("#1e3a5f")  // section headings & dividers
#let color-rule    = rgb("#d1d5db")  // hairline rules
#let color-link    = rgb("#1d4ed8")

// ---------- Page ----------
#set page(
  paper: "a4",
  margin: (top: 1.4cm, bottom: 1.4cm, left: 1.6cm, right: 1.6cm),
)

#set text(font: font-body, size: 10pt, fill: color-ink, lang: "en")
#set par(leading: 0.55em, justify: false)
#show link: it => text(fill: color-link)[#it]

// ---------- Helpers ----------
#let visible(bullet) = {
  if type(bullet) == str { return true }
  if not ("tags" in bullet) { return true }
  if variant == "full" { return true }
  return bullet.tags.contains(variant)
}

#let bullet-text(b) = if type(b) == str { b } else { b.text }

#let section(title) = {
  v(1.8em)
  block(
    above: 0.4em,
    below: 1em,
    sticky: true,
    grid(
      columns: (auto, 1fr),
      column-gutter: 0.6em,
      align: (left + horizon, left + horizon),
      text(
        font: font-head,
        size: 10pt,
        weight: "bold",
        tracking: 1.5pt,
        fill: color-accent,
        upper(title),
      ),
      line(length: 100%, stroke: 0.5pt + color-rule),
    ),
  )
}

#let role-header(company, role, location, start, end) = {
  block(below: 0.7em, breakable: false, sticky: true, {
    grid(
      columns: (1fr, auto),
      column-gutter: 1em,
      align: (left, right),
      [#text(weight: "bold", size: 10.5pt, company) #text(fill: color-muted, " · ") #role],
      text(fill: color-muted, size: 9.5pt, [#start – #end]),
    )
    if location != none and location != "" {
      v(-0.4em)
      text(fill: color-muted, size: 9pt, location)
    }
  })
}

#let bullet-list(items) = {
  let visible-items = items.filter(visible)
  if visible-items.len() == 0 { return }
  set list(indent: 0.6em, body-indent: 0.4em, spacing: 0.5em, marker: text(size: 7pt, fill: color-accent, "✦"))
  for it in visible-items {
    list(bullet-text(it))
  }
}

// ---------- Pill helpers (for the skill map) ----------
#let color-pill-bg = rgb("#eef2f6")  // pale slate-blue background

#let pill(label) = box(
  inset: (x: 0.55em, y: 0.32em),
  outset: (y: 0.18em),
  fill: color-pill-bg,
  radius: 3pt,
  text(size: 8.5pt, fill: color-accent, weight: "medium", label),
)

#let skill-group-pills(label, items) = block(
  below: 1.1em,
  breakable: false,
  {
    block(below: 0pt,
      text(
        font: font-head,
        size: 8pt,
        weight: "bold",
        tracking: 1pt,
        fill: color-muted,
        upper(label),
      )
    )
    v(0.45em, weak: false)
    for item in items {
      pill(item)
      h(3pt)
    }
  }
)

// =============================================================================
// HEADER
// =============================================================================
#let name-block = block(above: 0pt, below: 10pt, {
  text(font: font-head, size: 22pt, weight: "bold", data.name)
  if "title" in data and data.title != "" {
    v(2pt)
    text(size: 11pt, fill: color-muted, data.title)
  }
})

#let contact-line = {
  let parts = ()
  if "phone"    in data.contact { parts.push(data.contact.phone) }
  if "email"    in data.contact { parts.push(link("mailto:" + data.contact.email, data.contact.email)) }
  if "location" in data.contact { parts.push(data.contact.location) }
  if "links"    in data.contact {
    for l in data.contact.links {
      parts.push(link(l.url, l.label))
    }
  }
  let sep = text(fill: color-muted, "  ·  ")
  set text(size: 9.5pt, fill: color-muted)
  for (i, p) in parts.enumerate() {
    if i > 0 { sep }
    p
  }
}

#let has-photo = (
  photo-mode != "no"
    and "photo" in data
    and data.photo != ""
)

#if has-photo {
  let photo-size = 3.2cm
  let photo-path = if data.photo.starts-with("/") { data.photo } else { "/" + data.photo }
  grid(
    columns: (1fr, auto),
    column-gutter: 1em,
    align: (left + horizon, right + horizon),
    {
      name-block
      contact-line
    },
    box(
      clip: true,
      radius: 50%,
      width: photo-size,
      height: photo-size,
      image(photo-path, width: photo-size, height: photo-size, fit: "cover"),
    ),
  )
} else {
  name-block
  contact-line
}

// =============================================================================
// SUMMARY
// =============================================================================
#if "summary" in data and data.summary != "" {
  section("Summary")
  block(above: 0.4em, par(leading: 0.6em, data.summary))
}

// =============================================================================
// SKILLS — visual pill map (top of CV, after summary, before experience)
// =============================================================================
#if "skills" in data and data.skills.len() > 0 {
  let visible-skills = data.skills.filter(g => {
    if not ("variants" in g) { return true }
    if variant == "full" { return true }
    return g.variants.contains(variant)
  })
  if visible-skills.len() > 0 {
    section("Skills")
    let n = visible-skills.len()
    let split2 = 1 + calc.ceil((n - 1) / 2)
    grid(
      columns: (1fr, 1fr, 1fr),
      column-gutter: 1.5em,
      {
        for group in visible-skills.slice(0, 1) {
          skill-group-pills(group.category, group.items)
        }
      },
      {
        for group in visible-skills.slice(1, split2) {
          skill-group-pills(group.category, group.items)
        }
      },
      {
        for group in visible-skills.slice(split2) {
          skill-group-pills(group.category, group.items)
        }
      },
    )
  }
}

// =============================================================================
// EXPERIENCE
// =============================================================================
#if "experience" in data and data.experience.len() > 0 {
  section("Experience")
  for job in data.experience {
    role-header(
      job.company,
      job.role,
      job.at("location", default: ""),
      job.start,
      job.end,
    )
    if "summary" in job and job.summary != "" {
      block(below: 0pt, text(fill: color-muted, size: 9.5pt, style: "italic", job.summary))
      v(0.8em, weak: false)
    }
    bullet-list(job.bullets)
    v(0.4em)
  }
}

// =============================================================================
// PROJECTS  (only render if there's something visible in this variant)
// =============================================================================
#if "projects" in data {
  let projects-with-visible-bullets = data.projects.filter(p =>
    p.bullets.filter(visible).len() > 0
  )
  if projects-with-visible-bullets.len() > 0 {
    section("Selected Projects")
    for proj in projects-with-visible-bullets {
      block(breakable: false, sticky: true, below: 0.3em, {
        let name = text(weight: "bold", size: 10.5pt, proj.name)
        if "url" in proj and proj.url != "" {
          grid(
            columns: (1fr, auto),
            column-gutter: 1em,
            align: (left, right),
            name,
            text(size: 9.5pt, link(proj.url, proj.url.replace("https://", "").replace("http://", ""))),
          )
        } else {
          name
        }
        if "stack" in proj and proj.stack.len() > 0 {
          v(-0.2em)
          text(fill: color-muted, size: 9pt, proj.stack.join(" · "))
        }
        if "summary" in proj and proj.summary != "" {
          v(0.3em)
          text(size: 9.5pt, proj.summary)
        }
      })
      v(0.45em, weak: false)
      bullet-list(proj.bullets)
      v(0.4em)
    }
  }
}

// =============================================================================
// EDUCATION
// =============================================================================
#if "education" in data and data.education.len() > 0 {
  section("Education")
  for edu in data.education {
    block(below: 0.3em, {
      grid(
        columns: (1fr, auto),
        column-gutter: 1em,
        align: (left, right),
        [#text(weight: "bold", edu.school) #text(fill: color-muted, " · ") #edu.degree],
        text(fill: color-muted, size: 9.5pt, [#edu.start – #edu.end]),
      )
      if "note" in edu and edu.note != "" {
        v(-0.4em)
        text(fill: color-muted, size: 9pt, edu.note)
      }
    })
    v(0.2em)
  }
}

// =============================================================================
// CERTIFICATIONS & LANGUAGES (two columns, inline)
// =============================================================================
#let has-certs = "certifications" in data and data.certifications.len() > 0
#let has-langs = "languages" in data and data.languages.len() > 0
#if has-certs or has-langs {
  section("Certifications & Languages")
  grid(
    columns: (1fr, 1fr),
    column-gutter: 1.2em,
    align: (left + top, left + top),
    {
      if "certifications" in data and data.certifications.len() > 0 {
        text(fill: color-muted, weight: "bold", size: 9.5pt, "Certifications")
        v(0.2em)
        set list(indent: 0.4em, body-indent: 0.4em, spacing: 0.4em, marker: text(size: 7pt, fill: color-accent, "✦"))
        for c in data.certifications { list(text(size: 9.5pt, c)) }
      }
    },
    {
      if "languages" in data and data.languages.len() > 0 {
        text(fill: color-muted, weight: "bold", size: 9.5pt, "Languages")
        v(0.2em)
        set list(indent: 0.4em, body-indent: 0.4em, spacing: 0.4em, marker: text(size: 7pt, fill: color-accent, "✦"))
        for l in data.languages {
          list(text(size: 9.5pt, [#text(weight: "bold", l.name) #text(fill: color-muted, [ — #l.level])]))
        }
      }
    },
  )
}

// =============================================================================
// INTERESTS
// =============================================================================
#if "interests" in data and data.interests != "" {
  v(0.4em)
  block(text(fill: color-muted, size: 9.5pt, style: "italic", data.interests))
}
