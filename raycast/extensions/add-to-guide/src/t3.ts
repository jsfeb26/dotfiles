import { spawn } from "child_process";
import { mkdtempSync, writeFileSync } from "fs";
import { tmpdir } from "os";
import { join } from "path";
import { T3_CLI, VAULT_DIR } from "./config";
import { type Prompt, promptText } from "./prompt";

/** T3 refuses longer messages. A 2-hour video's transcript can go over this. */
const MAX_MESSAGE_LENGTH = 120_000;

/** Returns the whole prompt, or the instructions and the path of a temp file with the content if it's too long. */
export function toMessage(prompt: Prompt): string {
  const text = promptText(prompt);
  if (text.length <= MAX_MESSAGE_LENGTH) return text;
  const path = join(mkdtempSync(join(tmpdir(), "add-to-guide-")), "content.md");
  writeFileSync(path, prompt.content);
  return `${prompt.instructions}

The content is too long for a message, so I saved it to this file: ${path}
Read the whole file before you start. If a read returns only part of it, keep reading from there until you reach the closing tag on the last line.`;
}

/** Starts a thread in the second brain project and returns its id. The prompt goes through stdin because pages can be long. */
export function startThread(title: string, prompt: Prompt): Promise<string> {
  const message = toMessage(prompt);
  return new Promise((resolve, reject) => {
    const child = spawn(T3_CLI, ["thread", "start", "--title", title, VAULT_DIR, "-"]);
    let stdout = "";
    let stderr = "";
    child.stdout.on("data", (chunk) => (stdout += chunk));
    child.stderr.on("data", (chunk) => (stderr += chunk));
    child.stdin.on("error", () => {}); // The close handler reports the real failure.
    child.on("error", reject);
    child.on("close", (code) => {
      if (code === 0) resolve(stdout.trim());
      else reject(new Error(stderr.trim() || stdout.trim() || `t3 exited with code ${code}`));
    });
    child.stdin.end(message);
  });
}
