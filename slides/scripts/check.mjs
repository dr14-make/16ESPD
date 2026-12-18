// The workspace check CI runs before publishing: with the shared images copied into place, every
// image and exported card page a deck references exists, every image a book chapter references
// exists, the site builds into dist/ with no dead link, the book builds into dist/book/, and every
// deck builds into dist/<deck>/.
import { existsSync, readdirSync, readFileSync } from "node:fs"
import { dirname, join, relative } from "node:path"
import { extractImagesUsage, parseSync } from "@slidev/parser/core"
import { BOOK, build, buildBook, buildSite, DECKS, decks, WORKSPACE } from "./decks.mjs"
import "./images.mjs"

// A CardExport names a page that scripts/export_deck_cards.jl writes under the deck's public/cards/.
const CARD_EXPORT = /<CardExport\s+notebook="([^"]+)"\s+name="([^"]+)"/g

// Quarto renders the web and EPUB editions past a missing image without a word, and only the PDF
// fails on it, so the book's references are checked here.
const BOOK_IMAGE = /!\[[^\]]*\]\(\s*<?([^)\s>]+)|<img\b[^>]*\bsrc="([^"]+)"/g

const all = decks()
const failures = []

for (const deck of all) {
  for (const file of markdownFiles(join(DECKS, deck))) {
    const markdown = readFileSync(file, "utf8")
    const where = (line) => `${relative(WORKSPACE, file)}:${line}`
    for (const slide of parseSync(markdown, file).slides) {
      for (const src of extractImagesUsage(slide.content, slide.frontmatter)) {
        if (!resolves(src, file, deck)) failures.push(`${where(slide.start + 1)}: image ${src} resolves to nothing`)
      }
      for (const [, notebook, name] of slide.content.matchAll(CARD_EXPORT)) {
        const page = join(DECKS, deck, "public", "cards", notebook, `${name}.html`)
        if (!existsSync(page)) failures.push(`${where(slide.start + 1)}: card ${notebook}/${name} has no exported page`)
      }
    }
  }
}

for (const file of readdirSync(BOOK).filter((name) => name.endsWith(".qmd"))) {
  const path = join(BOOK, file)
  readFileSync(path, "utf8")
    .split("\n")
    .forEach((text, index) => {
      for (const [, markdown, html] of text.matchAll(BOOK_IMAGE)) {
        const src = markdown ?? html
        if (!resolves(src, path)) failures.push(`${relative(WORKSPACE, path)}:${index + 1}: image ${src} resolves to nothing`)
      }
    })
}

if (failures.length === 0) {
  try {
    buildSite()
  } catch (error) {
    failures.push(`site: ${error.message}`)
  }
}

if (failures.length === 0) {
  try {
    buildBook()
  } catch (error) {
    failures.push(`book: ${error.message}`)
  }
}

if (failures.length === 0) {
  for (const deck of all) {
    try {
      build(deck)
    } catch (error) {
      failures.push(`${deck}: ${error.message}`)
    }
  }
}

if (failures.length > 0) {
  console.error(failures.join("\n"))
  console.error(`\ncheck failed: ${failures.length} problem(s)`)
  process.exit(1)
}
console.log(`check passed: site, book, ${all.join(", ")}`)

function markdownFiles(dir) {
  return readdirSync(dir, { withFileTypes: true }).flatMap((e) => {
    if (e.isDirectory()) return ["public", "node_modules"].includes(e.name) ? [] : markdownFiles(join(dir, e.name))
    return e.name.endsWith(".md") ? [join(dir, e.name)] : []
  })
}

/**
 * Relative paths resolve from the Markdown file; absolute ones from the deck's `public/`, or for
 * the book (no deck) from the book's root.
 */
function resolves(src, file, deck) {
  if (/^(https?:|data:)/.test(src)) return true
  const root = deck ? join(DECKS, deck, "public") : BOOK
  const path = src.startsWith("/") ? join(root, src) : join(dirname(file), src)
  return existsSync(decodeURI(path))
}
