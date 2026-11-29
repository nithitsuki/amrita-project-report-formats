// ============================================================================
//  AMRITA PROJECT REPORT — TYPST TEMPLATE
//  CSE / CSE-AI / AIDS, or a fully custom programme.
//
//  Compile with:  typst compile report-template.typ
//
//  Edit the block below, then write your chapters at the bottom of this file.
// ============================================================================

// ---------------------------------------------------------------------------
//  1. CHOOSE YOUR PROGRAMME
//     course: "CSE" | "CSE-AI" | "AIDS" | "custom"
// ---------------------------------------------------------------------------
#let course = "CSE"

// Used only when course == "custom". All fields are required.
#let custom = (
  roll-prefix: "BL.EN.U4CSE2",
  degree: "BACHELOR OF TECHNOLOGY",
  branch: ("COMPUTER SCIENCE AND ENGINEERING",),
  school: "AMRITA SCHOOL OF COMPUTING, BENGALURU",
  footer: "Dept. of CSE, ASC, Bengaluru",
)

// Optional per-document overrides that work with any course.
// Example: (branch: ("COMPUTER SCIENCE AND ENGINEERING", "(Artificial Intelligence)"),)
#let overrides = (:)

// ---------------------------------------------------------------------------
//  2. YOUR DETAILS
// ---------------------------------------------------------------------------
#let title = "Project Title"
#let guide = "<GUIDE NAME AND DESIGNATION>"
#let month = "December 2026"

// Leave as none to get the three placeholder rows for your programme's prefix.
// Or provide: ((roll: "BL.EN.U4CSE2------", name: "A. Student"), ...)
#let students = none

#let abstract = [One paragraph summary of the project..]

// Leave as none for the standard acknowledgement text. Or replace it with
// your own content.
#let acknowledgements = none

// ============================================================================
//  TEMPLATE CODE — you normally do not need to edit below this line.
// ============================================================================

#let presets = (
  "CSE": (
    roll-prefix: "BL.EN.U4CSE2",
    degree: "BACHELOR OF TECHNOLOGY",
    branch: ("COMPUTER SCIENCE AND ENGINEERING",),
    school: "AMRITA SCHOOL OF COMPUTING, BENGALURU",
    footer: "Dept. of CSE, ASC, Bengaluru",
  ),
  "CSE-AI": (
    roll-prefix: "BL.EN.U4AIE2",
    degree: "BACHELOR OF TECHNOLOGY",
    branch: ("COMPUTER SCIENCE AND ENGINEERING", "(Artificial Intelligence)"),
    school: "AMRITA SCHOOL OF COMPUTING, BENGALURU",
    footer: "Dept. of CSE, ASC, Bengaluru",
  ),
  "AIDS": (
    roll-prefix: "BL.EN.U4AID2",
    degree: "BACHELOR OF TECHNOLOGY",
    branch: ("ARTIFICIAL INTELLIGENCE AND DATA SCIENCE",),
    school: "AMRITA SCHOOL OF ARTIFICIAL INTELLIGENCE, BENGALURU",
    footer: "Dept. of CSE, ASAI, Bengaluru",
  ),
)

// Shared document state.
#let chapter-title = state("chapter-title", "")
#let chapter-c = counter("chapter")
#let section-c = counter("section")
#let subsec-c = counter("subsec")
#let fig-c = counter("fig")
#let tab-c = counter("tab")

#let red = rgb("#ff0000")
#let rule = rgb("#000000")

#let headernote = block(above: 5.6pt, align(left)[
  #text(size: 8pt, weight: "bold", fill: red)[
    Chapter name to be included in the leftside of the header
  ]
])

#let figurenote = block(above: 5.6pt, align(center)[
  #set par(leading: 10.51pt, spacing: 0pt)
  #text(size: 14pt, weight: "bold", fill: red)[
    All figures must be numbered and titled.\
    All figures should be referred and explained in detailed
  ]
])

// ---------------------------------------------------------------------------
//  Chapter / section helpers
// ---------------------------------------------------------------------------
#let headernote-text(body) = align(left)[
  #text(size: 8pt, weight: "bold", fill: red)[#body]
]

#let chapter(name, notes: (), top-gap: 22.82pt, body) = {
  chapter-title.update(name)
  chapter-c.step()
  section-c.update(0)
  subsec-c.update(0)
  fig-c.update(0)
  tab-c.update(0)
  pagebreak(weak: true)
  set par(leading: 0pt, spacing: 0pt)
  v(6.9pt)
  for (i, n) in notes.enumerate() {
    if i > 0 { v(12.6pt) }
    headernote-text(n)
  }
  v(if notes.len() > 0 { 17.65pt } else { top-gap })
  context {
    let n = chapter-c.get().first()
    align(center)[
      #text(size: 14pt, weight: "bold")[CHAPTER - #n]
      #v(23.7pt)
      #text(size: 14pt, weight: "bold")[#upper(name)]
    ]
    v(17.8pt)
    metadata((kind: "heading", level: 1, num: str(n), title: name, body: true))
  }
  set par(leading: 9.985pt, spacing: 15.985pt, first-line-indent: 0pt)
  body
}

#let section(name, body) = {
  section-c.step()
  subsec-c.update(0)
  context {
    let c = chapter-c.get().first()
    let s = section-c.get().first()
    let num = numbering("1.1", c, s)
    v(4.5pt)
    block[#text(size: 12pt, weight: "bold")[#num#h(0.6em)#name]]
    v(6pt)
    metadata((kind: "heading", level: 2, num: num, title: name, body: true))
  }
  body
}

#let subsection(name, body) = {
  subsec-c.step()
  context {
    let c = chapter-c.get().first()
    let s = section-c.get().first()
    let ss = subsec-c.get().first()
    let num = numbering("1.1.1", c, s, ss)
    v(10pt)
    block[#text(size: 12pt, weight: "bold")[#num#h(0.6em)#name]]
    v(4pt)
    metadata((kind: "heading", level: 3, num: num, title: name, body: true))
  }
  body
}

// ---------------------------------------------------------------------------
//  Figure and table helpers
// ---------------------------------------------------------------------------
#let fig(body, caption) = {
  fig-c.step()
  context {
    let c = chapter-c.get().first()
    let n = fig-c.get().first()
    let num = numbering("1.1", c, n)
    block(breakable: false)[
      #align(center)[#body]
      #v(-3.35pt)
      #align(center)[#text(size: 12pt, weight: "bold")[Fig. #num: #caption]]
    ]
    metadata((kind: "figure", num: num, title: caption))
  }
}

#let tab(cols, cells, caption) = {
  tab-c.step()
  context {
    let c = chapter-c.get().first()
    let n = tab-c.get().first()
    let num = numbering("1.1", c, n)
    block[
      #align(center)[#text(size: 12pt, weight: "bold")[Table #num: #caption]]
      #v(0.93pt)
      #align(center)[
        #table(
          columns: (auto,) * cols,
          align: left,
          stroke: none,
          inset: (x: 6pt, y: 0pt),
          row-gutter: 6.5pt,
          ..cells,
        )
      ]
    ]
    metadata((kind: "table", num: num, title: caption))
  }
}

#let placeholder-box = rect(
  width: 70%,
  height: 1.6in,
  stroke: 0.4pt + rule,
  inset: 3pt,
)[
  #align(center + horizon)[#text(style: "italic")[Insert figure here]]
]

// ---------------------------------------------------------------------------
//  Table rules (booktabs-like)
// ---------------------------------------------------------------------------
#let toprule = table.hline(stroke: 0.8pt)
#let midrule = table.hline(stroke: 0.4pt)
#let bottomrule = table.hline(stroke: 0.8pt)

// ---------------------------------------------------------------------------
//  TOC / lists
// ---------------------------------------------------------------------------
#let heading-entries() = query(metadata).filter(m => {
  let v = m.value
  type(v) == dictionary and v.at("kind", default: "") == "heading"
})

#let toc-page() = {
  pagebreak(weak: true)
  set par(leading: 0pt, spacing: 0pt)
  v(24.79pt)
  align(center)[#text(size: 14pt, weight: "bold")[TABLE OF CONTENTS]]
  v(29.07pt)
  align(right)[#text(size: 12pt, weight: "bold")[Page No.]]
  v(11.75pt)
  context {
    for entry in heading-entries() {
      let lvl = entry.value.level
      let pn = counter(page).at(entry.location()).first()
      let pg = if entry.value.body { numbering("1", pn) } else { numbering("i", pn) }
      let title = upper(entry.value.title)
      let numbered = entry.value.num != none and entry.value.num != ""
      let (pad, labelw, label, disp) = if lvl == 1 {
        if numbered {
          (0pt, 0pt, "", [CHAPTER #entry.value.num – #title])
        } else {
          (18pt, 0pt, "", title)
        }
      } else if lvl == 2 {
        (36pt, 32.4pt, [#entry.value.num], title)
      } else {
        (68.4pt, 43.2pt, [#entry.value.num], title)
      }
      block(
        height: 19.70pt,
        above: if lvl == 1 { 3pt } else { 0pt },
      )[
        #grid(
          columns: (pad, labelw, auto, 1fr, auto),
          column-gutter: 0pt,
          align: (left, left, left, left, right),
          [], label, disp,
          [#box(width: 100%, inset: (left: 0.5em, right: 6pt))[#repeat([.#h(4.2pt)])]],
          [#pg],
        )
      ]
    }
  }
}

#let list-page(kind, title) = {
  pagebreak(weak: true)
  set par(leading: 0pt, spacing: 0pt)
  v(25.4pt)
  align(center)[#text(size: 14pt, weight: "bold")[#title]]
  context {
    metadata((kind: "heading", level: 1, num: none, title: title, body: false))
  }
  v(44.35pt)
  context {
    let items = query(metadata).filter(m => {
      let v = m.value
      type(v) == dictionary and v.at("kind", default: "") == kind
    })
    for it in items {
      let pn = counter(page).at(it.location()).first()
      block(height: 32.38pt)[
        #grid(
          columns: (0pt, 39.6pt, auto, 1fr, auto),
          column-gutter: 0pt,
          align: (left, left, left, left, right),
          [], [#it.value.num], [#it.value.title],
          [#box(width: 100%, inset: (left: 0.5em, right: 6pt))[#repeat([.#h(4.2pt)])]],
          [#numbering("1", pn)],
        )
      ]
    }
  }
}

// ---------------------------------------------------------------------------
//  Main template
// ---------------------------------------------------------------------------
#let amrita-report(
  course: "CSE",
  custom: (:),
  overrides: (:),
  title: "Project Title",
  students: none,
  guide: "<GUIDE NAME AND DESIGNATION>",
  month: "December 2026",
  abstract: [One paragraph summary of the project..],
  acknowledgements: none,
  body,
) = {
  assert(
    course in ("CSE", "CSE-AI", "AIDS", "custom"),
    message: "course must be \"CSE\", \"CSE-AI\", \"AIDS\" or \"custom\"",
  )
  let base = if course == "custom" { custom } else { presets.at(course) }
  let cfg = base + overrides
  let branch = if type(cfg.branch) == str { (cfg.branch,) } else { cfg.branch }
  let rows = if students == none {
    (("Name1", "——"), ("Name2", "—–"), ("Name3", "—–")).map(pair => (
      roll: cfg.roll-prefix + pair.at(1),
      name: pair.at(0),
    ))
  } else {
    students
  }

  set document(title: title)
  set page(
    paper: "us-letter",
    margin: (top: 1.38in, bottom: 1.18in, left: 1.58in, right: 1.18in),
  )
  set text(font: "Times New Roman", size: 12pt, lang: "en")
  set par(justify: true, leading: 9.985pt, spacing: 15.985pt)

  // ---------------- Title page ----------------
  page(
    header: none,
    footer: none,
    numbering: none,
  )[
    #set par(leading: 0pt, spacing: 0pt)
    #align(center)[
      #v(68.6pt)
      #block[#text(size: 14pt, weight: "bold")[#title]]
      #v(22.3pt)
      #block[#text(size: 12pt)[A PROJECT REPORT]]
      #v(23.8pt)
      #block[#text(size: 14pt, weight: "bold", style: "italic")[Submitted by]]
      #v(25.9pt)
      #block[
        #set par(leading: 6.5pt)
        #grid(
          columns: (auto, auto),
          column-gutter: 32.4pt,
          row-gutter: 22.44pt,
          align: left,
          ..rows.map(r => ([#r.roll], [#r.name])).flatten(),
        )
      ]
      #v(29.6pt)
      #block[#text(size: 14pt, weight: "bold", style: "italic")[
        in partial fulfillment for the award of the degree of
      ]]
      #v(31.6pt)
      #block[#text(size: 14pt, weight: "bold")[#cfg.degree]]
      #v(28.1pt)
      #block[#text(size: 11pt)[IN]]
      #v(28.4pt)
      #block[
        #set par(leading: 6.5pt)
        #stack(
          dir: ttb,
          spacing: if branch.len() > 1 { 12.48pt } else { 0pt },
          ..branch.map(l => text(size: 12pt)[#l]),
        )
      ]
      #v(if branch.len() > 1 { 18.17pt } else { 21.75pt })
      #block[#image("amrita_logo.png", width: 1.75in)]
      #v(21.75pt)
      #block[#text(size: 12pt)[#cfg.school]]
      #v(25.6pt)
      #block[#text(size: 14pt)[AMRITA VISHWA VIDYAPEETHAM]]
      #v(24.5pt)
      #block[#text(size: 12pt)[BENGALURU 560 035]]
      #v(24.4pt)
      #block[#text(size: 12pt)[#upper(month)]]
    ]
  ]

  // ---------------- Front matter ----------------
  set page(
    numbering: "i",
    header: none,
    footer: context align(center)[
      #set text(font: "Calibri", size: 11pt)
      #v(3.65pt)
      #counter(page).display()
    ],
  )
  counter(page).update(1)

  // Acknowledgements
  pagebreak(weak: true)
  v(25.4pt)
  align(center)[#text(size: 14pt, weight: "bold")[ACKNOWLEDGEMENTS]]
  v(18.2pt)
  context {
    metadata((kind: "heading", level: 1, num: none, title: [ACKNOWLEDGEMENTS], body: false))
  }
  set par(leading: 13.725pt, spacing: 19.665pt, first-line-indent: 0pt)
  if acknowledgements == none [
    The satisfaction that accompanies successful completion of any task would be incomplete without mention of people who made it possible, and whose constant encouragement and guidance have been source of inspiration throughout the course of this project work.

    #set par(first-line-indent: 0.5in)
    We offer our sincere pranams at the lotus feet of #strong[“AMMA”, MATA AMRITANANDAMAYI DEVI] who showered her blessing upon us throughout the course of this project work.

    We owe our gratitude to #strong[Prof. Manoj P.], Director, Amrita Vishwa Vidyapeetham Bengaluru Campus. We would like to place our heartfelt gratitude to #strong[Dr. Gopalakrishnan E.A.,] Principal, Amrita School of Computing and Amrita School of Artificial Intelligence, Bengaluru for his valuable support and inspiration.

    It is a great pleasure to express our gratitude and indebtedness to our project guide #text(fill: red, weight: "bold")[#guide], Department of Computer Science and Engineering, Amrita School of Computing, Bengaluru for her/his valuable guidance, encouragement, moral support, and affection throughout the project work.

    We would like to thank express our gratitude to project panel members for their suggestions, encouragement, and moral support during the process of project work and all faculty members for their academic support. Finally, we are forever grateful to our parents, who have loved, supported and encouraged us in all our endeavors.
  ] else {
    acknowledgements
  }

  // Abstract
  pagebreak(weak: true)
  v(25.4pt)
  align(center)[#text(size: 14pt, weight: "bold")[ABSTRACT]]
  v(18.2pt)
  context {
    metadata((kind: "heading", level: 1, num: none, title: [ABSTRACT], body: false))
  }
  set par(leading: 13.725pt, spacing: 19.665pt, first-line-indent: 0pt)
  text(fill: red)[#abstract]

  // TOC + lists
  toc-page()
  list-page("figure", [LIST OF FIGURES])
  list-page("table", [LIST OF TABLES])

  // ---------------- Body ----------------
  pagebreak(weak: true)
  set page(
    numbering: "1",
    header: context {
      set text(font: "Calibri", size: 11pt)
      grid(
        columns: (1fr, auto),
        column-gutter: 0pt,
        align(left)[#chapter-title.get()],
        align(right)[#month],
      )
    },
    footer: context {
      set text(font: "Calibri", size: 11pt)
      v(3.65pt)
      grid(
        columns: (1fr, auto),
        column-gutter: 0pt,
        align(left)[#cfg.footer],
        align(right)[Page | #counter(page).display()],
      )
    },
  )
  counter(page).update(1)
  set par(leading: 9.985pt, spacing: 15.985pt, first-line-indent: 0pt)

  body
}

// ============================================================================
//  3. WRITE YOUR REPORT
// ============================================================================

#show: amrita-report.with(
  course: course,
  custom: custom,
  overrides: overrides,
  title: title,
  students: students,
  guide: guide,
  month: month,
  abstract: abstract,
  acknowledgements: acknowledgements,
)

#chapter("Introduction", notes: (
  "The content of the report should be of minimum 50 pages",
  "Chapter name to be included in the leftside of the header",
))[
  In the past few years, there has been a huge change in Customer Relationship Management and one such aspect is Salesforce. #strong[(Ensure the line spacing is 1.5 and alignment has to be justified and not left aligned / not right aligned / center aligned)]

  #v(16pt)
  #figurenote

  #section("Introduction to …")[
    Write the introduction here. Refer to every figure and table in the text, for example Fig. 1.1 shows the role hierarchy and Table 1.1 lists the model parameters [1].

    #v(-1.14pt)
    #fig(placeholder-box, [Role hierarchy])

    #v(3.5pt)
    #tab(3, (
      toprule,
      [*Parameter*], [*Value*], [*Description*],
      midrule,
      [Learning rate], [0.001], [Optimizer step size],
      [Epochs], [50], [Training passes],
      bottomrule,
    ), [Table of model parameters])
  ]

  #v(12.84pt)
  #section("Motivation")[
    Write the motivation here.
  ]
]

#chapter("Literature Survey")[
  #v(11pt)
  #figurenote
  #v(26pt)
  #headernote

  #v(6.3pt)
  #section("Title of Section")[
    Literature review text [2].

    #v(2.6pt)
    #fig(placeholder-box, [Creating a web to lead form])

    #v(12.4pt)
    #tab(2, (
      toprule,
      [*Attribute*], [*Value*],
      midrule,
      [Number of samples], [—],
      [Number of classes], [—],
      bottomrule,
    ), [Dataset specifications])
  ]

  #v(26.5pt)
  #section("Title of Section")[
    Text.
  ]
]

#chapter("System Requirements and Analysis", notes: (
  "Chapter name to be included in the leftside of the header",
))[
  #v(-3.03pt)
  #section("Software Requirements")[
    List the software requirements here.
  ]

  #v(6.76pt)
  #section("Hardware Requirements")[
    List the hardware requirements here (if hardware project).
  ]

  #v(13pt)
  #headernote
  #v(23.8pt)
  #figurenote
]

#chapter("System Design")[
  #v(27pt)
  #align(center)[
    #set par(leading: 6.5pt, spacing: 0pt)
    #text(weight: "bold")[
      Any architectural diagram is must…\
      Low level Design with description\
      High Level Design with description
    ]
  ]

  #v(23.86pt)
  #figurenote

  #v(7.8pt)
  #section("High Level Design")[
    Describe the architecture diagram here.
  ]

  #v(6.8pt)
  #section("Low Level Design")[
    Describe the low level design here.
  ]
]

#chapter("System Implementation", notes: (
  "Chapter name to be included in the leftside of the header",
))[
  #v(11pt)
  #figurenote

  #v(7.7pt)
  #section("Modules Used with Description")[
    Describe each module here.
  ]

  #v(6.8pt)
  #section("Implementation Details")[
    Text.

    #subsection("Sub Module")[
      Text.
    ]
  ]
]

#chapter("System Testing", notes: (
  "Chapter name to be included in the leftside of the header",
))[
  Write the testing details here.
]

#chapter("Results and Analysis", notes: (
  "Chapter name to be included in the leftside of the header",
))[
  Write the results here.
]

#chapter("Conclusion and Future Scope", notes: (
  "Chapter name to be included in the leftside of the header",
))[
  Write the conclusion and future scope here.
]

// ---------------- References ----------------
#chapter-title.update("REFERENCES")
#pagebreak(weak: true)
#v(25.4pt)
#align(center)[#text(size: 14pt, weight: "bold")[REFERENCES]]
#v(14.66pt)
#context {
  metadata((kind: "heading", level: 1, num: none, title: [REFERENCES], body: true))
}
#set par(leading: 6.5pt, spacing: 0pt)
Follow IEEE format and if websites are there put it at the end and also books.
#v(31.4pt)
#grid(
  columns: (28.9pt, 1fr),
  column-gutter: 0pt,
  row-gutter: 8.5pt,
  align: (left, left),
  [#pad(left: 6pt)[[1].]], [R.E. Uhrig, “Introduction to Artificial Neural Networks”, Industrial Electronics, Control, and Instrumentation, Proceedings of the IEEE IECON 21st International Conference, Vol. 1, pp. 33-37, 1995.],
  [#pad(left: 6pt)[[2].]], [Domenico Luca Carn, Domenico Grimaldi, “ANN based demodulator for UMTS signal measurements”, Measurement Journal, Vol. 39, Issue. 10, pp. 877-883, 2006.],
  [#pad(left: 6pt)[[3].]], [Books and websites after other journal/ conference references.],
)
