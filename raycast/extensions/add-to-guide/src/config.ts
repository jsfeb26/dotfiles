import { homedir } from "os";
import { join } from "path";

export const VAULT_DIR = join(homedir(), "Dropbox/Obsidian Vaults/Agentic Second Brain");
export const GUIDES_DIR = join(VAULT_DIR, "Knowledge Base/Guides");
export const T3_CLI = join(homedir(), ".t3/bin/t3");
