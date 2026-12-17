# Website and CV: how everything fits together

Last updated: 2026-12-17.

This file explains how the personal website (this repository), the AlgoHPC lab
page, and the CV are maintained, which repository is the source of truth for
each piece of content, and how to do the common tasks. Read this before
changing anything structural.

## 1. The two repositories

| Repository | Visibility | Purpose |
|---|---|---|
| `smferdous1/smferdous1.github.io` (this one) | public | Jekyll site served by GitHub Pages. Home page, AlgoHPC lab page, teaching page, and the shared data files. |
| `smferdous1/CV-Ferdous` | **private** | LaTeX source of the CV, cover letter, and research statement. Linked to the Overleaf project through Overleaf's GitHub Sync. Must stay private; it used to contain a transcript. |

The site builds automatically on every push to `master` here. The CV builds
with a GitHub Actions workflow in the CV repo and pushes the PDF back here.

## 2. Where each kind of content lives

Edit content in exactly one place. Everything else is generated.

| Content | Single source | Appears on |
|---|---|---|
| Lab news | `_pages/group.md`, the `lab-news` list | website only |
| Research overview, join the lab | `_pages/group.md` | website only |
| Lab members | `_data/group.yml` | website only |
| Software list | `_data/software.yml` | website only |
| Topic groups for the publication filter | `_data/topics.yml` | website only |
| Teaching | `_teaching/*.md` (website), `CV/cv.tex` Teaching section (CV) | both, **edited separately** |
| Publications | `_publications/*.md` (website), `publications.bib` + the citation table in `CV/cv.tex` (CV) | both, **edited separately** |
| Awards, fellowships, news coverage | `_data/awards.yml` | both, generated into the CV |
| Program committees, journal and external reviewing | `_data/service.yml` | both, generated into the CV |
| Education, appointments, mentoring, community service | `CV/cv.tex` | CV only |
| Contact details | `_pages/about.md` Contact section; `preamble.tex` macros | both, edited separately |

"Edited separately" means the two copies are maintained by hand. Making the
publications BibTeX-driven for the website was discussed as a possible next
step but is not implemented (see section 8).

## 3. Website layout

The site is the academicpages / minimal-mistakes theme on Jekyll 3.9 (the
`github-pages` gem). Custom styling is appended at the end of
`_sass/_custom.scss`.

Pages:

- `_pages/about.md` — home page, `/`. Bio, recruiting notice, CV link, Contact section.
- `_pages/group.md` — the AlgoHPC lab page, `/algohpc/`. Old addresses `/algoister/`, `/algeer/`, `/group/`, `/lab/`, `/alert/` redirect here. The page has a sidebar (configured in its front matter) with `images/algohpc-diagram.svg` and on-this-page links. Sections in order: tagline and intro, recruiting notice, Lab news, Research, Publications, Software, Service, Awards and honors, People, Join the lab.
- `_pages/teaching.md` — lists `_teaching/*.md` newest first.
- `_pages/publications.md`, `_pages/research.md`, `_pages/cv.md`, `_pages/contact.md` — redirects only (to the lab page sections, the CV PDF, and the home page Contact section).

Navigation is `_data/navigation.yml`: AlgoHPC Lab, Teaching.

Includes used by the lab page:

- `_includes/publication-compact.html` — the publications box. Groups `_publications` by year, shows years >= 2018 (parameter `since`), hides entries with `status: unpublished` or `thesis`, derives citation keys, renders the topic filter bar, and pages the list 15 entries at a time (parameter `per_page`). Contains the filter and paging JavaScript.
- `_includes/pub-key.html` — derives a citation key such as `HPEC26a` from the venue: text inside `<strong>…</strong>` with spaces removed, plus `W` if the venue contains "workshop", plus `a`/`b`/… when the same venue repeats in a year. An explicit `key:` in a publication's front matter overrides this.
- `_includes/lab-service.html`, `_includes/lab-awards.html` — render `_data/service.yml` and `_data/awards.yml`.
- `_layouts/archive.html` — uses `title_html` from front matter when present (the green lab name in the heading).

The CV PDF is `files/pdf/CV-Ferdous.pdf`. **Never edit this file by hand**; it is overwritten by the CV workflow.

## 4. CV pipeline

Repository `CV-Ferdous`, workflow `.github/workflows/publish-cv.yml`
("Publish CV to website"). It runs on every push to `main`, nightly at 06:17
UTC, and manually from the Actions tab ("Run workflow").

Steps:

1. Clone this website repo (public, no credentials needed).
2. Copy `_data/awards.yml` and `_data/service.yml` into `CV-Ferdous/data/`.
3. Run `scripts/gen_cv_data.py` (lives in this website repo) to write `CV-Ferdous/generated/{fellowships,awards,coverage,service}.tex`.
4. Commit `data/` and `generated/` back to `CV-Ferdous` if they changed (uses the built-in Actions token, so this commit does not trigger another run).
5. Compile `main.tex` with XeLaTeX and biber (`xu-cheng/latex-action`). On the nightly run this and the following step are skipped unless step 4 changed something, so the website does not get a new PDF every night.
6. Push `main.pdf` to this repo as `files/pdf/CV-Ferdous.pdf` using a deploy key. The commit author is `cv-publisher`.

Credentials:

- Secret `WEBSITE_DEPLOY_KEY` in `CV-Ferdous` (Settings → Secrets and variables → Actions): private SSH key.
- Its public half is a deploy key with **write access** on this repo (Settings → Deploy keys, titled "CV publisher").
- To rotate: generate a new ed25519 pair, replace both halves, done.

`CV/cv.tex` includes the generated fragments with `\input{generated/...}` in
the Fellowships, Awards & Honors, News Coverage, and Professional Services
sections. Do not edit files under `generated/` or `data/` in the CV repo; the
next run overwrites them.

LaTeX notes: the preamble loads `fontawesome5` and `academicons`. The legacy
`fontawesome` package was removed because it conflicts with `fontawesome5` in
current TeX Live (Overleaf's older TeX Live tolerated it). If a build goes
red, open the run, expand "Show LaTeX errors if compilation failed", and look
for lines starting with `!`.

## 5. Overleaf

The Overleaf project is linked to `CV-Ferdous` with Overleaf's GitHub Sync.
Sync is manual in both directions:

- After editing in Overleaf: Menu → GitHub → "Push Overleaf changes to GitHub". This triggers the CV build.
- After anything changed on GitHub (a data sync, an edit from a local clone): Menu → GitHub → "Pull GitHub changes into Overleaf" **before** editing in Overleaf, otherwise the next sync produces a merge conflict dialog.

A local clone of `CV-Ferdous` may exist at `~/CV-Ferdous`. Pushing from it
also triggers the build. Pull into Overleaf afterwards.

## 6. Local preview of the website

```
./serve.sh
```

Serves at http://localhost:4000 with live reload, using Homebrew Ruby and a
small compatibility shim in `dev/`. `_config.dev.yml` overrides the site URL
for local use.

Do **not** run `bundle exec jekyll build` while `serve.sh` is running: it
rewrites `_site/` with production URLs and the preview loses its CSS. Changes
to `_config.yml` need a restart of `serve.sh`. The `.bundle/` folder is local
Bundler state and must not be committed.

## 7. Common tasks

**Add a lab news item.** Add a bullet at the top of the `lab-news` list in
`_pages/group.md`, format `* **Mon YYYY** text`. Website only.

**Add a publication.**
1. Website: create `_publications/YYYY-short-title.md` with `title`, `collection: publications`, `date`, `authors`, `venue` (put the short venue in `<strong>ABBR YY</strong>`, this becomes the citation key), optional `link`, `arxiv`, `paperurl`, `github`, `icore`, `award`, `status`, and `tags`. Tags should reuse existing names (see `_data/topics.yml`); a new tag must be added to a group in `topics.yml` or it lands in an "Other" row.
2. CV: add the BibTeX entry to `publications.bib` (include `eprint`/`archivePrefix={arXiv}` so the arXiv link prints), and add a `\Citation{[KEY]} & \fullcite{bibkey} \\` row to the right table in `CV/cv.tex`.

**Add an award, fellowship, or news coverage.** Add an entry to
`_data/awards.yml`. Fields: `year` (for ordering), optional `start`/`end`,
`text` in Markdown (`**bold**`, `*italic*`, `[label](url)`), optional
`recipient: Ferdous` (website prints "Ferdous receives the …"), `pubkey`
(links to the publication on the website), `coverage` list, and `web: false`
for CV-only items. The CV picks it up on the next build.

**Add program committee or journal service.** Edit `_data/service.yml`.
`program_committee` entries have `venue`, `name`, `years`, optional `note`.
`journal_reviewer` is a plain list. `external_review` is CV-only.

**Add a lab member.** Edit `_data/group.yml`; add a square photo under
`images/` (crop with `sips`, keep headroom). Consider a Graduate Students or
Research Mentoring row in `CV/cv.tex` as well.

**Add software.** Append to `_data/software.yml` with `name`, `url`,
`language`, `description`, `keys` (citation keys of companion papers).

**Add a course.** Website: new file in `_teaching/`. CV: Teaching Experience
table in `CV/cv.tex`.

**Force a CV rebuild.** CV repo → Actions → "Publish CV to website" → Run workflow.

## 8. Status and open items

Done (Dec 2026): lab page with topic-filtered, paged publications and
automatic citation keys; news, software, service, awards sections; CV
auto-publish pipeline; shared awards/service data; CV updated for UNC
Charlotte, AlgoHPC, ICLR 2027, HPEC 2026, arXiv ids.

Not done / ideas:

- Publications are still entered twice (website front matter and BibTeX). A
  generator from `publications.bib` plus a small metadata file (tags, CORE
  rank, award) into `_publications/*.md` would remove the duplication.
- Teaching and contact details are also duplicated by hand.
- The CV repo history still contains the removed transcript PDF in two old
  commits. Purging it needs a history rewrite and relinking Overleaf; left
  as-is because the repo is private.
