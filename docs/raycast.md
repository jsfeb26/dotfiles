# Raycast

[← All tools](README.md)

- [Add to Guide](#add-to-guide)
- [GitHub Checkout PR Branch](#github-checkout-pr-branch)
- [Jira Create Branch](#jira-create-branch)
- [GitHub Permalink to Claude Ref](#github-permalink-to-claude-ref)
- [Switch Ambient Env](#switch-ambient-env)
- [Toggle Localhost ↔ Product Staging](#toggle-localhost--product-staging)
- [Decode Query Params](#decode-query-params)
- [Login to ACS](#login-to-acs)
- [Toggle NoTunes](#toggle-notunes)
- [Restart the Dock](#restart-the-dock)

## Add to Guide

Sends the article, newsletter email, or YouTube video in the current browser tab to a guide in my second brain.

**Why:** No copying and pasting links, text, or transcripts. It reads the page from my logged-in browser, so it also works on Gmail and on paid posts I have access to.

**How to use it:**

1. Open the article, email, or video in the browser. For Gmail, open the email itself, not the inbox
2. Open Raycast and run `Add to Guide`
3. Search for a guide and press `Enter`

This starts a thread in T3 Code that writes the source into the guide. Once the message says `Sent to T3`, I can switch tabs or close the browser.

**Other ways to use it:**

| To | Do this |
| --- | --- |
| Add to several guides | Press `Cmd + S` on each one, then `Enter`. The highlighted guide is always included, even if it isn't checked |
| Create a new guide | Type its name and pick `Create new guide` |
| Add to existing guides and a new one | Press `Cmd + S` on each existing guide first. Then type the new guide's name and pick `Create new guide`. It goes to all of them |
| Let the skill choose the guide | Pick a topic folder (folder icon) |
| Switch to another browser window's page | Use the dropdown next to the search bar |
| Copy the prompt without sending it | Press `Cmd + Enter` |

### What gets added

One section per source, with a TL;DR, the full details, and action items when the source has real steps. YouTube sections also link to the matching times in the video. The source link is saved without tracking params.

### When it finishes

| Result | What I see |
| --- | --- |
| It worked and needs nothing from me | A Mac notification listing the guides, and the T3 thread settles itself. Click the notification to see the full message |
| It has a multiple-choice question | A pop-up on screen. After I answer, it keeps going |
| I miss the pop-up | It closes after 20 minutes and the question moves to the T3 thread |
| It needs something pasted, or something went wrong | No notification. The T3 thread stays open |

If I pick `Leave it` for a source that's already saved, the thread settles without a notification.

### If it's already saved

It never analyzes the same source twice.

| Guides you pick | What happens |
| --- | --- |
| Only the guide that has it | Says it's already there and changes nothing |
| Only a guide that doesn't have it | Asks whether to leave, move, or copy it |
| Several, and at least one has it | Copies the same section to the others without asking, unless the saved copies differ. Then it asks which one to copy |
| Several, and none has it | Writes it once, then copies it to the others |

### How it gets YouTube transcripts

It tries these in order.

1. Raycast reads it from the open tab. The message says `with transcript`
2. If that fails, the message says `link only`, and the guide skill downloads it with `yt-dlp`
3. If the download fails, the thread asks me to paste the transcript. For example, the video is private, has no captions, isn't in English, or YouTube blocks the download (a 429 error). For a 429, I can also click `Show transcript` under the video and run `Add to Guide` again

When pasting a transcript, include the timestamps. Without them, the section won't link to times in the video.

### How it works

The extension only captures the page and starts the thread. The `guide` skill in my second brain (`.claude/skills/guide/skill.md`) writes the section, so change the skill to change what guides look like. Running the skill directly in Claude Code with a link gives about the same result, but it can't open emails or paid posts.

[Setup](../README.md#install-add-to-guide-extension) · [Code](../raycast/extensions/add-to-guide)

## GitHub Checkout PR Branch

Checks out the branch of the GitHub PR open in Chrome, in `~/dev/ambient/product`.

**Why:** No copying the branch name, saving my current work, and switching by hand.

**How to use it:**

1. Open the PR in Chrome
2. Open Raycast and run `GitHub Checkout PR Branch`

It copies the branch name, checks out the branch, and opens the first Ghostty tab.

### What happens to uncommitted changes

It commits everything on the current branch, including untracked files, as `wip` and skips the commit hooks. To get the changes back, switch to that branch and run `git reset HEAD~1`.

### If the branch didn't change

It says `Successfully checked out` even when git fails, so check the branch in the terminal. The usual causes are that the branch is already checked out in a worktree, or the PR comes from a fork. The branch name is on the clipboard, so run `git checkout <branch>` to see the error.

[Setup](../README.md#add-script-commands) · [Code](../raycast/script-commands/checkout-github-pr-branch.sh)

## Jira Create Branch

Creates a branch named after the Jira ticket open in Chrome, in `~/dev/ambient/product`.

**Why:** Starts the branch from the latest `origin/main` with the right name, without copying the ticket key.

**How to use it:**

1. Open the ticket in Chrome. The link has to look like `/browse/ABC-123`
2. Open Raycast and run `Jira Create Branch`

It copies the ticket key and opens the first Ghostty tab. If the branch already exists, it switches to it.

Uncommitted changes aren't saved first. They move to the new branch, or git stops if they conflict with it.

[Setup](../README.md#add-script-commands) · [Code](../raycast/script-commands/create-git-branch-from-jira.sh)

## GitHub Permalink to Claude Ref

Turns a copied GitHub link to specific lines into a Claude Code file reference and pastes it at the cursor.

**Why:** Points Claude at the exact lines I'm looking at on GitHub. For example, `https://github.com/org/repo/blob/main/src/app.ts#L10-L20` becomes `@src/app.ts#L10-20`.

**How to use it:**

1. On GitHub, select the lines and copy the permalink
2. Put the cursor in the Claude Code prompt
3. Open Raycast and run `GitHub Permalink to Claude Ref`

The path starts at the repo root, so run Claude Code from there. Links without line numbers don't work.

[Setup](../README.md#add-script-commands) · [Code](../raycast/script-commands/github-permalink-to-claude-ref.sh)

## Switch Ambient Env

Opens the current Ambient page in another environment, in a new tab.

**Why:** Compares the same page across environments without editing the URL.

**How to use it:**

1. Open the page in Chrome, on any `ambient.ai` environment or localhost
2. Open Raycast, pick `Switch Ambient Env`, and type an environment from the table

| Type | Opens |
| --- | --- |
| `app` | `app.ambient.ai` |
| `beta` | `beta.ambient.ai` |
| `main` | `main.ambient.ai` |
| `prerelease` | `prerelease.ambient.ai` |
| `internal` | `product.prod.ambient.ai` |
| `product-beta` | `product-beta.ambient.ai` |
| `localhost` or `local` | `localhost:3000` |

For staging, use [Toggle Localhost ↔ Product Staging](#toggle-localhost--product-staging).

[Setup](../README.md#add-script-commands) · [Code](../raycast/script-commands/switch-ambient-prod-env.sh)

## Toggle Localhost ↔ Product Staging

Opens the current page on staging if I'm on localhost, or on localhost if I'm on staging, in a new tab.

**Why:** Checks whether something happens only on my machine without editing the URL.

**How to use it:**

1. Open the page in Chrome
2. Open Raycast and run `Toggle Localhost`

| From | Opens |
| --- | --- |
| `localhost:3000` or `localhost:3001` | `product.eng.ambient.ai` |
| `product.eng.ambient.ai` or `product-staging.ambient.ai` | `localhost:3000` |

[Setup](../README.md#add-script-commands) · [Code](../raycast/script-commands/toggle-localhost-staging.sh)

## Decode Query Params

Shows the compressed query params in the current Ambient URL as readable JSON and copies it.

**Why:** Shows what state a link holds, such as filters and time ranges, with timestamps turned into dates.

**How to use it:**

1. Open the page in Chrome, on `ambient.ai` or `localhost:3000`
2. Open Raycast and run `Decode Query Params`

[Setup](../README.md#add-script-commands) · [Code](../raycast/script-commands/decode-query-params.sh)

## Login to ACS

Logs in to ACS using the token from a copied GraphQL request.

**Why:** No picking the token out of the request headers and building the login link by hand.

**How to use it:**

1. Log in at the `LOGIN_URL` from `~/dotfiles/.env`
2. In Chrome DevTools, open the Network tab and find a GraphQL request
3. Right-click it and pick `Copy` → `Copy as cURL`
4. Open Raycast and run `Login to ACS`

The copied request contains a live login token, so don't paste it anywhere else.

[Setup](../README.md#add-script-commands) · [Code](../raycast/script-commands/login-to-acs.sh)

## Toggle NoTunes

Turns noTunes on or off. While it's on, Apple Music can't open by itself.

**Why:** Stops Apple Music from opening when I press play or connect headphones. Turn it off to use Apple Music.

**How to use it:** Open Raycast and run `Toggle NoTunes`. The message says whether it's now on or off.

[Setup](../README.md#add-script-commands) · [Code](../raycast/script-commands/toggle-notunes.sh)

## Restart the Dock

Restarts the Dock.

**Why:** Fixes a stuck Dock or Mission Control without logging out.

**How to use it:** Open Raycast and run `Restart the Dock`.

[Setup](../README.md#add-script-commands) · [Code](../raycast/script-commands/restart-dock.sh)
