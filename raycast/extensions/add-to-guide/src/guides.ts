import { existsSync, readdirSync, readFileSync } from "fs";
import { join } from "path";
import { GUIDES_DIR } from "./config";

export type Topic = { name: string; scope: string };
export type Guide = { name: string; topics: Topic[] };

/** Each guide is a folder with an index file of the same name. */
export function listGuides(dir = GUIDES_DIR): Guide[] {
  return readdirSync(dir, { withFileTypes: true })
    .filter((entry) => entry.isDirectory() && existsSync(indexPath(dir, entry.name)))
    .map(({ name }) => ({ name, topics: parseTopics(readFileSync(indexPath(dir, name), "utf8")) }))
    .sort((a, b) => a.name.localeCompare(b.name));
}

function indexPath(dir: string, guide: string): string {
  return join(dir, guide, `${guide}.md`);
}

/** Reads the lines under "## Topics", such as "- **Hair Health:** hair loss, regrowth, and graying". */
function parseTopics(index: string): Topic[] {
  const section = index.split(/^## Topics$/m)[1]?.split(/^## /m)[0] ?? "";
  return [...section.matchAll(/^- \*\*(.+?):?\*\*:?[ \t]*(.*)$/gm)].map(([, name, scope]) => ({ name, scope }));
}
