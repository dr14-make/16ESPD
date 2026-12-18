# The book is Quarto

The book *Introduction to Dyad by building a smart car*, the readout of each lecture, is a Quarto
book project in the top-level `book/`, written in `.qmd`. One source builds three formats: a
website, a PDF and an EPUB. VitePress, which ADR 0004 chose for the landing page and the guides,
builds only the web; a book that stands on its own also has to be downloaded, printed and read on
an e-reader. Quarto's book type gives numbered chapters, appendices, cross-references and the
download links, and renders the PDF through Typst, which ships inside Quarto, so neither CI nor an
author needs a LaTeX install.

## Consequences

- Quarto is pinned in `mise.toml` with the repo's other tools, and the Pages workflow installs it
  through mise. `npm run check` renders the book after the site, since the site's build empties
  `dist/`, and copies it to `dist/book/`, published at `/16ESPD/book/` with the PDF and EPUB
  beside its pages.
- No code runs at book build time. A figure is a file the decks already save; an interactive
  block becomes its static figure, as in the handout.
- The book takes its images from `slides/images/` like the decks and the site: `scripts/images.mjs`
  copies every folder into `book/img/<folder>/`, gitignored. Quarto builds the web and EPUB
  editions past a missing image without a word, so `npm run check` fails on any image a chapter
  references that does not exist, naming the chapter and line, before anything is built.
- Dyad code is highlighted in all three formats by a KDE syntax definition, `book/dyad.xml`,
  whose keywords follow Dyad Studio's grammar. It is kept by hand.
- The landing page links into the book with `target="_self"`, as into a deck, and VitePress does
  not dead-link check those links.
- The text is CC BY 4.0; figures credited to others stay under their owners' terms and are listed
  in `book/credited-figures.yml`, so that one can be replaced quickly.
