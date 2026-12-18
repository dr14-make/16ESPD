import { spawnSync } from "node:child_process"
import { cpSync, existsSync, readdirSync } from "node:fs"
import { basename, dirname, join } from "node:path"
import { fileURLToPath } from "node:url"

export const WORKSPACE = dirname(dirname(fileURLToPath(import.meta.url)))
export const DECKS = join(WORKSPACE, "decks")
export const DIST = join(WORKSPACE, "dist")
export const BOOK = join(dirname(WORKSPACE), "book")

/** Every folder in `decks/` holding a `slides.md` is a deck, named after the folder. */
export function decks() {
  return readdirSync(DECKS, { withFileTypes: true })
    .filter((e) => e.isDirectory() && existsSync(join(DECKS, e.name, "slides.md")))
    .map((e) => e.name)
    .sort()
}

/** The published URL of a deck is `/16ESPD/<deck>/`, which links already given out rely on. */
export function build(deck) {
  run("slidev", ["build", join(DECKS, deck, "slides.md"), "--base", `/16ESPD/${deck}/`, "--out", join(DIST, deck)])
}

/** The handout is the deck's slides as a PDF, published beside the built deck. */
export function exportHandout(deck) {
  run("slidev", ["export", join(DECKS, deck, "slides.md"), "--output", join(DIST, deck, "handout.pdf")])
}

/**
 * The landing page and the guides, built by VitePress from `site/` into the root of dist/. Its
 * build empties dist/, so it runs before any deck is built.
 */
export function buildSite() {
  run("vitepress", ["build", "site"])
}

/**
 * The book, rendered by Quarto from `../book/` in all its formats and published at
 * `/16ESPD/book/`. The site's build empties dist/, so it runs after the site.
 */
export function buildBook() {
  spawn("quarto", ["render", BOOK])
  cpSync(join(BOOK, "_book"), join(DIST, "book"), { recursive: true })
}

function run(tool, args) {
  spawn(join(WORKSPACE, "node_modules", ".bin", tool), args)
}

function spawn(bin, args) {
  const result = spawnSync(bin, args, { cwd: WORKSPACE, stdio: "inherit" })
  if (result.error) throw result.error
  if (result.status !== 0) throw new Error(`${basename(bin)} ${args.join(" ")} exited with ${result.status}`)
}
