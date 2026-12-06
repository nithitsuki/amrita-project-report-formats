# Amrita Project Report Formats

Report templates for the B.Tech project courses **23CSE498**, **22AIE498** and
**23AID498** at Amrita School of Computing / Amrita School of Artificial
Intelligence, Bengaluru.

The repository contains the coordinators' Word templates, their LaTeX sources,
and one configurable **Typst** template that covers all three programmes. It
also carries the smaller **23CSE472** course-project format as a secondary
extra; see [Course project reports](#extra-course-project-reports-23cse472).

## What it looks like

[![Three title pages: CSE, CSE-AI and AIDS](docs/preview-courses.png)](typst/preview.pdf)

*One Typst file, three values of `course`. The cover switches the roll-number
prefix, degree/branch line, school name and footer automatically.*

[![Table of contents and a chapter page](docs/preview-pages.png)](typst/preview.pdf)

*Generated table of contents, running chapter header and footer, red template
notes, figure box and table. Click either image to open the full CSE preview.*

The 23CSE472 course-project format is a separate extra; see the
[course-project section](#extra-course-project-reports-23cse472).

## Try it

Two copy-paste commands. They install Git and Typst if missing, clone the
template into an `amrita-report-demo` folder in your home directory, compile the
demo, and open the folder and PDF.

**Linux / macOS**

```sh
u=https://raw.githubusercontent.com/nithitsuki/amrita-project-report-formats/main/scripts/bootstrap.sh; f="${TMPDIR:-/tmp}/amrita-bootstrap.sh"; rm -f "$f"; if command -v curl >/dev/null 2>&1; then curl -fsSL "$u" -o "$f" || true; fi; if [ ! -s "$f" ] && command -v wget >/dev/null 2>&1; then wget -qO "$f" "$u" || true; fi; if [ -s "$f" ]; then bash "$f"; else echo "Could not download the bootstrap script. Install curl or wget and check the repository URL."; fi
```

**Windows (PowerShell)**

```powershell
$u='https://raw.githubusercontent.com/nithitsuki/amrita-project-report-formats/main/scripts/bootstrap.ps1'; $p=Join-Path $env:TEMP 'amrita-bootstrap.ps1'; Remove-Item $p -Force -ErrorAction SilentlyContinue; if (Get-Command curl.exe -ErrorAction SilentlyContinue) { curl.exe -fsSL $u -o $p }; if ((Test-Path $p) -and ((Get-Item $p).Length -eq 0)) { Remove-Item $p -Force }; if (-not (Test-Path $p) -and (Get-Command wget.exe -ErrorAction SilentlyContinue)) { wget.exe -qO $p $u }; if (-not (Test-Path $p)) { Invoke-WebRequest -UseBasicParsing $u -OutFile $p }; if (Test-Path $p) { powershell -NoProfile -ExecutionPolicy Bypass -File $p } else { Write-Host "Could not download the bootstrap script. Install curl or wget and check the repository URL." }
```

The script can be run again to pull the latest template; it does not overwrite an
existing `demo/report.typ`. If Git or Typst cannot be installed automatically,
it prints the manual install link and leaves the demo folder open.

The same script builds the course-project demo when you pass `--course`
(Linux/macOS) or `-Course` (Windows).

### Choose your programme

In `demo/report.typ` (or `typst/report-template.typ`), set one line:

```typ
#let course = "CSE"      // "CSE" | "CSE-AI" | "AIDS" | "custom"
```

Compile manually any time:

```sh
cd amrita-report-demo/demo
typst compile report.typ
```

### Custom programme

Set `course` to `"custom"` and fill every field:

```typ
#let course = "custom"

#let custom = (
  roll-prefix: "BL.EN.U4XYZ2",
  degree: "BACHELOR OF TECHNOLOGY",
  branch: ("MY BRANCH",),
  school: "MY SCHOOL, BENGALURU",
  footer: "Dept. of XYZ, Bengaluru",
)
```

`branch` is an array — add a second string if the branch name needs two lines.
Any single field can also be overridden for a built-in course:

```typ
#let overrides = (
  footer: "Dept. of CSE, ASC, Bengaluru",
)
```

### Your details

```typ
#let title = "Project Title"
#let guide = "<GUIDE NAME AND DESIGNATION>"
#let month = "December 2026"

#let students = (
  (roll: "BL.EN.U4CSE2------", name: "Name1"),
  (roll: "BL.EN.U4CSE2------", name: "Name2"),
)
```

Leave `students` as `none` to keep the three placeholder rows for your
programme's roll prefix.

## General guidelines

From the UG Project Coordinators' circular of **13 October 2026**.

**Report preparation**

- The attached template must be strictly followed.
- Sections marked in red are placeholders and must be replaced with details
  specific to your project.
- Any deviation from the template means the report is rejected and must be
  redone.
- Reports must pass the required quality checks before submission.
- The Turnitin similarity index must be within **10%**.
- AI-generated content must not exceed **20%** (Turnitin analysis).
- The project guide signs only after confirming compliance with the above.

**Submission**

- Submit **(team size + 1)** copies.
- All copies must be spiral-bound and signed by the project guide.

## Format differences

- **Word** reports 16 pages; **LaTeX** and **Typst** produce 15. Word's table of
  contents spills onto an extra page.
- Word indents the first line of each paragraph and does not hyphenate. LaTeX
  and Typst use block paragraphs and hyphenate long words.
- Word keeps `<Chapter Name>` / `<Month, year>` as manual header placeholders.
  LaTeX and Typst insert the chapter name and month automatically.
- The LaTeX version includes worked examples of sections, a figure box and a
  table in Chapters 1–2. The Typst template mirrors that layout.
- Typst matches the LaTeX page geometry, fonts and 15-page structure closely,
  but a few paragraph line breaks can differ because the two engines break
  lines differently. Pick one format and use it throughout.

## Extra: course project reports (23CSE472)

[![Course-project title page, contents and chapters](docs/preview-course.png)](typst/course-preview.pdf)

The coordinator's **course-project** format for 23CSE472 - Artificial
Intelligence and Robotics is included as a secondary format. It is not the
capstone template. Use it only when your course asks for this report.

- Minimum **25 pages** (not 50).
- **A4**, Computer Modern, 0.8 in margins.
- Title page, **bonafide certificate**, acknowledgements, abstract, contents,
  list of figures, list of tables, and **abbreviations**.
- Six fixed chapters: Introduction, System Design, Methodology Used, System
  Implementation, Results and Analysis, Conclusion.
- Header: chapter name (left) / month (right). Footer:
  `Dept. of CSE, ASC, Bengaluru` / `Page n`.
- LaTeX: `latex/Course-Project.tex`; compile with `pdflatex` twice.
- Typst: `typst/course-report.typ`; compile with
  `typst compile course-report.typ`.
- Word: the coordinator supplied no `.docx`, so no Word version is included.

Try the course demo:

```sh
# Linux / macOS
./scripts/bootstrap.sh --course
```

```powershell
# Windows
.\scripts\bootstrap.ps1 -Course
```

The LaTeX source fixes four build problems in the circulated file: an undefined
`\justify`, a `\vskip` without a length, a case-sensitive logo path, and
contents/list entries added after the lists. It also uses continuous roman
numbering in the front matter instead of resetting to `i` at the contents
page. The visible layout otherwise follows the official PDF.

The Typst port is checked against the LaTeX output; matched text-block
positions stay within 0.2% of the page height on average, with a worst case
under 1%.

## Disclaimer

These templates were circulated by the UG Project Coordinators at Amrita School
of Computing / Amrita School of Artificial Intelligence, Bengaluru. This is not
an official Amrita repository. Contact your project coordinator for
authoritative instructions.
