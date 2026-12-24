import { spawn } from "child_process";
import { T3_CLI, VAULT_DIR } from "./config";

/** Starts a thread in the second brain project and returns its id. The prompt goes through stdin because pages can be long. */
export function startThread(title: string, prompt: string): Promise<string> {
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
    child.stdin.end(prompt);
  });
}
