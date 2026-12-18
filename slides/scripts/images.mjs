// Copies each folder of images/ to every place that publishes it. A deck serves images only from
// its own public/, the site only from site/public/ and the book only from its own folder, so an
// image several of them use is copied into each.
// The copies are build output and gitignored: edit the image under images/.
import { cpSync, existsSync, readdirSync, rmSync } from "node:fs"
import { join } from "node:path"
import { WORKSPACE } from "./decks.mjs"

// The lecture deck reuses hands-on images, so it serves each source folder under its own name.
const COPIES = {
  "handson-01": [
    "decks/handson-01/public/img",
    "site/public/handson/lecture-01/img",
    "decks/lecture-01/public/img/handson-01",
  ],
  "handson-02": ["decks/handson-02/public/img", "site/public/handson/lecture-02/img"],
  "lecture-01": ["decks/lecture-01/public/img/lecture-01", "site/public/lecture/lecture-01/img"],
  "lecture-02": ["decks/lecture-02/public/img/lecture-02"],
  "lecture-03": ["decks/lecture-03/public/img/lecture-03", "site/public/lecture/lecture-03/img"],
  "lecture-04": ["decks/lecture-04/public/img/lecture-04", "site/public/lecture/lecture-04/img"],
  "lecture-05": ["decks/lecture-05/public/img/lecture-05", "site/public/lecture/lecture-05/img"],
  "lecture-07": ["site/public/lecture/lecture-07/img"],
  "lecture-08": ["site/public/lecture/lecture-08/img"],
  // Slides under shared/ are lecture-neutral and reach a deck through `src:`; their images come along.
  shared: ["decks/lecture-08/public/img/shared"],
}

// A chapter may reuse any lecture's images, so the book gets every folder, as img/<folder>.
for (const folder of readdirSync(join(WORKSPACE, "images"))) {
  COPIES[folder] = [...(COPIES[folder] ?? []), `../book/img/${folder}`]
}

for (const [folder, targets] of Object.entries(COPIES)) {
  for (const target of targets) {
    rmSync(join(WORKSPACE, target), { recursive: true, force: true })
    if (!existsSync(join(WORKSPACE, "images", folder))) continue
    cpSync(join(WORKSPACE, "images", folder), join(WORKSPACE, target), { recursive: true })
  }
}
