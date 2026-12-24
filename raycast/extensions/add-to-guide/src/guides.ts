import { readdirSync } from "fs";
import { basename, dirname } from "path";
import { GUIDES_DIR } from "./config";

export type Guide = {
  /** Path inside the guides folder, without .md (e.g. "Health/Mental Health") */
  id: string;
  name: string;
  folder?: string;
  /** A topic folder's routing file (e.g. Health/Health.md). The guide skill picks the guide inside it. */
  isTopicFolder: boolean;
};

export function listGuides(dir = GUIDES_DIR): Guide[] {
  return readdirSync(dir, { recursive: true, encoding: "utf8" })
    .filter((path) => path.endsWith(".md") && !path.split("/").some((part) => part.startsWith(".")))
    .map((path) => {
      const id = path.slice(0, -".md".length);
      const name = basename(id);
      const folder = dirname(id) === "." ? undefined : dirname(id);
      return { id, name, folder, isTopicFolder: folder !== undefined && basename(folder) === name };
    })
    .sort((a, b) => a.name.localeCompare(b.name));
}
