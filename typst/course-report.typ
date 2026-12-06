// ============================================================================
//  AMRITA COURSE PROJECT REPORT - TYPST TEMPLATE
//  23CSE472 - Artificial Intelligence and Robotics
//
//  This is the COURSE-PROJECT format (minimum 25 pages). It is NOT the
//  capstone template. For 23CSE498 / 22AIE498 / 23AID498 use
//  report-template.typ.
//
//  Compile with:  typst compile course-report.typ
//
//  Edit the block below, then write your chapters at the bottom of this file.
// ============================================================================

// ---------------------------------------------------------------------------
//  1. YOUR DETAILS
// ---------------------------------------------------------------------------
#let title = "Project Title"
#let coursecode = "23CSE472"
#let coursename = "ARTIFICIAL INTELLIGENCE AND ROBOTICS"
#let degree = "Bachelor of Technology"
#let branch = "Computer Science and Engineering"
#let school = "Amrita School of Computing"
#let university = "Amrita Vishwa Vidyapeetham"
#let campus = "Bengaluru - 560 035"
#let month = "December 2026"

#let guide = "<GUIDE NAME>"
#let guidedesignation = "<DESIGNATION>"
#let guidedepartment = "Dept. of CSE"
#let guideschool = "Amrita School of Computing, Bengaluru"
#let guideuniversity = "Amrita Vishwa Vidyapeetham, India"

// Leave as none for four placeholder rows. Or provide:
// ((roll: "BL.SC.U4CSE24——", name: "A. Student"), ...)
#let students = none

#let abstract = [One paragraph summary of the project...]

// ============================================================================
//  TEMPLATE CODE - you normally do not need to edit below this line.
// ============================================================================
#let body-font = ("New Computer Modern", "Libertinus Serif")
#let red = rgb("#ff0000")

#let chapter-title = state("chapter-title", "")
#let chapter-c = counter("chapter")
#let section-c = counter("section")
#let subsec-c = counter("subsec")
#let fig-c = counter("fig")
#let tab-c = counter("tab")

#let rows = if students == none {
  (1, 2, 3, 4).map(n => (
    roll: "BL.SC.U4CSE24——",
    name: "Name" + str(n),
  ))
} else {
  students
}

// ---------------------------------------------------------------------------
//  Heading helpers
// ---------------------------------------------------------------------------
#let chapter(name, body) = {
  chapter-title.update(upper(name))
  chapter-c.step()
  section-c.update(0)
  subsec-c.update(0)
  fig-c.update(0)
  tab-c.update(0)
  pagebreak(weak: true)
  set par(leading: 0pt, spacing: 0pt, first-line-indent: 0pt)
  v(95.2pt)
  context {
    let n = chapter-c.get().first()
    align(center)[
      #text(size: 24.88pt, weight: "bold")[Chapter #n]
      #v(40pt)
      #text(size: 24.88pt, weight: "bold")[#upper(name)]
    ]
    v(22.1pt)
    metadata((kind: "heading", level: 1, num: str(n), title: name, body: true))
  }
  set par(leading: 9.985pt, spacing: 9.985pt, first-line-indent: 15pt)
  body
}

#let section(name, body) = {
  section-c.step()
  subsec-c.update(0)
  context {
    let c = chapter-c.get().first()
    let s = section-c.get().first()
    let num = numbering("1.1", c, s)
    v(27.9pt)
    block[#text(size: 17.28pt, weight: "bold")[#num#h(0.6em)#name]]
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

#let rednote(body) = align(left)[
  #set par(leading: 8pt, spacing: 0pt, first-line-indent: 0pt)
  #text(size: 14.4pt, weight: "bold", fill: red)[#body]
]

// ---------------------------------------------------------------------------
//  Figure and table helpers
// ---------------------------------------------------------------------------
#let fig(body, caption) = {
  fig-c.step()
  context {
    let c = chapter-c.get().first()
    let n = fig-c.get().first()
    let num = numbering("1.1", c, n)
    block(breakable: false, width: 100%)[
      #align(center)[#body]
      #v(6pt)
      #align(center)[#text(size: 12pt, weight: "bold")[Figure #num: #caption]]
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
    block(width: 100%)[
      #align(center)[#text(size: 12pt, weight: "bold")[Table #num: #caption]]
      #v(3pt)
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
  stroke: 0.4pt + black,
)[
  #align(center + horizon)[#text(style: "italic")[Insert figure here]]
]

#let toprule = table.hline(stroke: 0.8pt)
#let midrule = table.hline(stroke: 0.4pt)
#let bottomrule = table.hline(stroke: 0.8pt)

// ---------------------------------------------------------------------------
//  Contents and lists
// ---------------------------------------------------------------------------
#let heading-entries() = query(metadata).filter(m => {
  let v = m.value
  type(v) == dictionary and v.at("kind", default: "") == "heading"
})

#let toc-page() = {
  pagebreak(weak: true)
  set par(leading: 0pt, spacing: 0pt, first-line-indent: 0pt)
  v(87.3pt)
  align(center)[#text(size: 24.88pt, weight: "bold")[TABLE OF CONTENTS]]
  v(50.8pt)
  context {
    for entry in heading-entries() {
      let lvl = entry.value.level
      let pn = counter(page).at(entry.location()).first()
      let pg = if entry.value.body { numbering("1", pn) } else { numbering("i", pn) }
      let numbered = entry.value.num != none and entry.value.num != ""
      if lvl == 1 {
        let label = if numbered { [#entry.value.num#h(0.7em)] } else { [] }
        block(height: 18pt, above: 11.3pt)[
          #grid(
            columns: (1fr, auto),
            column-gutter: 0pt,
            align: (left, right),
            [#text(weight: "bold")[#label#upper(entry.value.title)]],
            [#pg],
          )
        ]
      } else {
        block(height: 18pt)[
          #grid(
            columns: (18pt, 27.6pt, auto, 1fr, auto),
            column-gutter: 0pt,
            align: (left, left, left, left, right),
            [], [#entry.value.num], [#entry.value.title],
            [#box(width: 100%, inset: (left: 0.5em, right: 6pt))[#repeat([.#h(4.2pt)])]],
            [#pg],
          )
        ]
      }
    }
  }
}

#let list-page(kind, title) = {
  pagebreak(weak: true)
  set par(leading: 0pt, spacing: 0pt, first-line-indent: 0pt)
  v(87.3pt)
  align(center)[#text(size: 24.88pt, weight: "bold")[#title]]
  context {
    metadata((kind: "heading", level: 1, num: none, title: title, body: false))
  }
  v(60.1pt)
  context {
    let items = query(metadata).filter(m => {
      let v = m.value
      type(v) == dictionary and v.at("kind", default: "") == kind
    })
    for it in items {
      let pn = counter(page).at(it.location()).first()
      block(height: 32pt)[
        #grid(
          columns: (18pt, 27.6pt, auto, 1fr, auto),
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

#let frontheading(title, body) = {
  pagebreak(weak: true)
  set par(leading: 0pt, spacing: 0pt, first-line-indent: 0pt)
  v(4.7pt)
  align(center)[#text(size: 17.28pt, weight: "bold")[#title]]
  v(12.3pt)
  context {
    metadata((kind: "heading", level: 1, num: none, title: title, body: false))
  }
  set par(leading: 9.985pt, spacing: 9.985pt, first-line-indent: 15pt)
  body
}

// ---------------------------------------------------------------------------
//  Title page
// ---------------------------------------------------------------------------
#let title-page() = {
  page(paper: "a4", margin: 0.8in, header: none, footer: none, numbering: none)[
    #set text(font: body-font, size: 14.4pt, lang: "en")
    #let y17(v) = v - 55.6pt
    #let y14(v) = v - 56.0pt

    #place(top + center, dy: y17(60pt))[#text(size: 17.28pt, weight: "bold", fill: red)[#title]]
    #place(top + center, dy: y14(116.7pt))[#text(weight: "bold")[A PROJECT REPORT]]
    #place(top + center, dy: y14(139.3pt))[#text(weight: "bold")[(#coursecode #coursename)]]
    #place(top + center, dy: y14(194pt))[#text(weight: "bold")[Submitted by]]

    #for (i, s) in rows.enumerate() {
      place(top + center, dy: y17(256.7pt + i * 30.6pt))[
        #text(size: 17.28pt, fill: red)[#s.roll #h(1cm) #s.name]
      ]
    }

    #place(top + center, dy: y17(414pt))[#text(size: 17.28pt, weight: "bold")[#upper(degree)]]
    #place(top + center, dy: y14(466.7pt))[#text(weight: "bold")[IN]]
    #place(top + center, dy: y17(515.3pt))[#text(size: 17.28pt, weight: "bold")[#upper(branch)]]
    #place(top + center, dy: 499.1pt)[#image("amrita_logo_full.png", width: 3.1in)]
    #place(top + center, dy: y14(671.3pt))[#upper(school)]
    #place(top + center, dy: y14(693.3pt))[#upper(university)]
    #place(top + center, dy: y14(715.3pt))[#upper(campus)]
    #place(top + center, dy: y14(738pt))[#upper(month)]
  ]
}

// ---------------------------------------------------------------------------
//  Bonafide certificate
// ---------------------------------------------------------------------------
#let certificate-page() = {
  page(paper: "a4", margin: 0.8in, header: none, footer: none, numbering: none)[
    #set text(font: body-font, size: 12pt, lang: "en")
    #let y12(v) = v - 56.0pt
    #let y14(v) = v - 56.0pt
    #let y17(v) = v - 55.6pt

    #place(top + center, dy: y14(62pt))[#text(size: 14.4pt)[#upper(university)]]
    #place(top + center, dy: y14(86pt))[#text(size: 14.4pt)[#upper(school)]]
    #place(top + center, dy: y14(109.3pt))[#text(size: 14.4pt)[BENGALURU, 560035]]
    #place(top + center, dy: 79.3pt)[#image("amrita_logo_full.png", width: 2.48in)]
    #place(top + center, dy: y14(207.3pt))[#text(size: 14.4pt, weight: "bold")[BONAFIDE CERTIFICATE]]

    #place(top + center, dy: y12(241.3pt))[
      #block(width: 100%)[
        #set par(justify: false, leading: 10pt, spacing: 0pt)
        #align(center)[
          This is to certify that the project report entitled #text(weight: "bold")[“#text(fill: red)[#title]”] submitted by
        ]
      ]
    ]

    #for (i, s) in rows.enumerate() {
      place(top + left, dx: 139.1pt, dy: y17(272.7pt + i * 27.3pt))[
        #text(size: 17.28pt, fill: red)[#s.roll]
      ]
      place(top + left, dx: 293.1pt, dy: y17(272.7pt + i * 27.3pt))[
        #text(size: 17.28pt)[#s.name]
      ]
    }

    #place(top + left, dx: 0pt, dy: y12(388pt))[
      #block(width: 100%)[
        #set par(justify: false, leading: 10pt, spacing: 0pt, first-line-indent: 0pt)
        #align(center)[
          in partial fulfillment of the requirements of the course #coursecode\ - #coursename, as part of the #degree\ degree in #text(weight: "bold")[“#upper(branch)”], is a bonafide record of the work carried out under my guidance and supervision at #school, Bengaluru.
        ]
      ]
    ]

    #place(top + right, dx: -9.7pt, dy: y12(502.7pt))[#text(fill: red)[#guide]]
    #place(top + right, dx: -9.7pt, dy: y12(520.7pt))[#text(fill: red)[#guidedesignation]]
    #place(top + right, dx: -9.7pt, dy: y12(538.7pt))[#guidedepartment]
    #place(top + right, dx: -9.7pt, dy: y12(556.7pt))[#guideschool]
    #place(top + right, dx: -9.7pt, dy: y12(574pt))[#guideuniversity]

    #place(top + center, dy: y12(663.3pt))[
      This project report was evaluated on #text(fill: red, weight: "bold")[Date].
    ]
  ]
}

// ============================================================================
//  DOCUMENT
// ============================================================================
#set document(title: title)
#set page(paper: "a4", margin: 0.8in)
#set text(font: body-font, size: 12pt, lang: "en")
#set par(justify: true, leading: 9.985pt, spacing: 9.985pt, first-line-indent: 15pt)

#title-page()
#certificate-page()

// ---------------- Front matter ----------------
#set page(
  numbering: "i",
  header: none,
  footer: context {
    v(8.7pt)
    align(center)[#counter(page).display()]
  },
)
#counter(page).update(1)

#frontheading("ACKNOWLEDGEMENTS")[
  #set text(size: 11.6pt)
  The satisfaction that accompanies the successful completion of any task would be incomplete without mentioning the people who made it possible, and whose constant encouragement and guidance have been a source of inspiration throughout the course of this project work.

  We offer our sincere pranams at the lotus feet of #strong[“AMMA,” MATA AMRITANANDAMAYI DEVI], who showered her blessings upon us throughout the course of this project work.

  We owe our gratitude to #strong[Prof. Manoj P.], Director, Amrita Vishwa Vidyapeetham, Bengaluru Campus. We would like to place our heartfelt gratitude to #strong[Dr. Gopalakrishnan E. A.], Chairperson & Principal, Amrita School of Computing and Amrita School of AI, Bengaluru for his valuable support and inspiration.

  It is a great pleasure to express our gratitude and indebtedness to our faculty, #text(fill: red, weight: "bold")[#guide, #guidedesignation], Department of Computer Science and Engineering, #school, Bengaluru, for his/her valuable guidance, encouragement, and moral support throughout the project work.

  Finally, we are forever grateful to our parents, who have loved, supported, and encouraged us in all our endeavors.
]

#frontheading("ABSTRACT")[
  #text(fill: red)[#abstract]
]

#toc-page()
#list-page("figure", "List of Figures")
#list-page("table", "List of Tables")

// ---------------- Abbreviations ----------------
#pagebreak(weak: true)
#set par(leading: 0pt, spacing: 0pt, first-line-indent: 0pt)
#v(14pt)
#align(left)[#text(size: 24.88pt, weight: "bold")[Abbreviations]]
#v(60.7pt)
#context {
  metadata((kind: "heading", level: 1, num: none, title: "ABBREVIATIONS", body: false))
}
#grid(
  columns: (auto, auto, 1fr),
  column-gutter: 1cm,
  row-gutter: 10pt,
  align: (left, left, left),
  [TT], [--], [Truth Table],
  [ANF], [--], [Algebraic Normal Form],
)

// ---------------- Body ----------------
#set page(
  numbering: "1",
  margin: (top: 0.8in - 8pt, bottom: 0.8in, left: 0.8in, right: 0.8in),
  header: context {
    set text(font: body-font, size: 12pt)
    grid(
      columns: (1fr, auto),
      column-gutter: 0pt,
      align: (left, right),
      [#chapter-title.get()],
      [#month],
    )
  },
  footer: context {
    set text(font: body-font, size: 12pt)
    v(8.7pt)
    grid(
      columns: (1fr, auto),
      column-gutter: 0pt,
      align: (left, right),
      [Dept. of CSE, ASC, Bengaluru],
      [Page #counter(page).display()],
    )
  },
)
#counter(page).update(1)
#set par(justify: true, leading: 9.985pt, spacing: 9.985pt, first-line-indent: 15pt)

#chapter("INTRODUCTION")[
  #section("title of first section in this chapter")[
    Write the introduction here. Explain the problem and briefly how you solve it. Refer to every figure and table in the text.
  ]

  #section("second section if any")[Text.]
  #section("third section if any")[Text.]
  #section("fourth section if any")[Text.]
  #section("fifth section if any")[Text.]

  #v(24pt)
  #align(left)[
    #set par(leading: 0pt, spacing: 0pt, first-line-indent: 0pt)
    #h(18pt)#text(size: 12pt, weight: "bold", fill: red)[The content of the report should be a minimum of 25 pages.]
  ]
  #v(16.7pt)
  #rednote[
    Chapter name to be included in the left side of the header.\
    All figures must be numbered and titled.\
    All figures should be referred and explained in detail.
  ]
]

#chapter("SYSTEM DESIGN")[
  #section("title of first section in this chapter")[
    Write about the environment design and explain the system that is used for the project.

    #v(1.4pt)
    #rednote[
      All figures must be numbered and titled.\
      All figures should be referred and explained in detail.
    ]

    #v(6pt)
    #fig(placeholder-box, [add fig name])

    #v(15pt)
    Fig. 2.1 shows an example figure.
  ]
]

#chapter("METHODOLOGY USED")[
  #v(18.7pt)
  Write about the methodologies used in the project, such as forward or inverse kinematics, path planning, and control algorithms.

  #section("Methodology")[
    Describe the method here.
  ]
]

#chapter("SYSTEM IMPLEMENTATION")[
  #section("Modules used with description")[
    Describe each module here.

    #v(6pt)
    #rednote[
      All figures must be numbered and titled.\
      All figures should be referred and explained in detail.
    ]

    #v(16pt)
    #tab(2, (
      toprule,
      [*Module*], [*Description*],
      midrule,
      [Module A], [Description of module A],
      [Module B], [Description of module B],
      bottomrule,
    ), [Modules and their descriptions])

    #v(20pt)
    Table 4.1 lists the modules used in the project.
  ]
]

#chapter("RESULTS AND ANALYSIS")[
  #v(18.7pt)
  With figures, explain one ideal case and at least two non-ideal cases that were recorded during the project.

  #section("Ideal case")[
    Describe the ideal case here.
  ]

  #section("Non-ideal cases")[
    Describe at least two non-ideal cases here.
  ]
]

#chapter("CONCLUSION")[
  #v(18.7pt)
  Write the conclusion of the project here.
]

// ---------------- References ----------------
#chapter-title.update("REFERENCES")
#pagebreak(weak: true)
#set par(leading: 0pt, spacing: 0pt, first-line-indent: 0pt)
#v(88pt)
#align(center)[#text(size: 24.88pt, weight: "bold")[References]]
#v(42.7pt)
#context {
  metadata((kind: "heading", level: 1, num: none, title: "REFERENCES", body: true))
}
#set par(leading: 6pt, spacing: 6pt, first-line-indent: 0pt, justify: true)
#grid(
  columns: (28.9pt, 1fr),
  column-gutter: 0pt,
  row-gutter: 17pt,
  align: (left, left),
  [#pad(left: 6pt)[[1]]], [R. E. Uhrig, “Introduction to Artificial Neural Networks”, in #emph[Proceedings of the IEEE IECON 21st International Conference on Industrial Electronics, Control, and Instrumentation], vol. 1, 1995, pp. 33–37.],
  [#pad(left: 6pt)[[2]]], [D. L. Carn and D. Grimaldi, “ANN based demodulator for UMTS signal measurements”, #emph[Measurement], vol. 39, no. 10, pp. 877–883, 2006.],
)
