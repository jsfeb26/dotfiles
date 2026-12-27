# What's Set Up Here

Everything custom in these dotfiles that I can use, and how to use it. To set up a new machine, see the [main README](../README.md).

## [Raycast](raycast.md)

Open Raycast and type the name.

| Tool | Use it to |
| --- | --- |
| [Add to Guide](raycast.md#add-to-guide) | Save the article, newsletter, or video in the current browser tab to a guide in my second brain |
| [GitHub Checkout PR Branch](raycast.md#github-checkout-pr-branch) | Check out the branch of the PR open in Chrome |
| [Jira Create Branch](raycast.md#jira-create-branch) | Start a branch for the Jira ticket open in Chrome |
| [GitHub Permalink to Claude Ref](raycast.md#github-permalink-to-claude-ref) | Point Claude Code at lines I copied a link to on GitHub |
| [Switch Ambient Env](raycast.md#switch-ambient-env) | Open the current Ambient page in another environment |
| [Toggle Localhost ↔ Product Staging](raycast.md#toggle-localhost--product-staging) | Open the current page on staging or localhost |
| [Decode Query Params](raycast.md#decode-query-params) | Read the compressed query params in an Ambient URL |
| [Login to ACS](raycast.md#login-to-acs) | Log in to ACS with a copied GraphQL request |
| [Toggle NoTunes](raycast.md#toggle-notunes) | Stop Apple Music from opening by itself |
| [Restart the Dock](raycast.md#restart-the-dock) | Fix a stuck Dock or Mission Control |

## [Git](git.md)

Run these in the terminal, inside a repo.

| Tool | Use it to |
| --- | --- |
| [git pb](git.md#git-pb) | Push the current branch, with a rebase or force push if needed |
| [git cob](git.md#git-cob) | Start a branch from `origin/main` |
| [git z](git.md#git-z) | Go back to the previous branch |
| [gitsb](git.md#gitsb) | Search for a branch and switch to it |
| [git wb](git.md#git-wb) | Find which remote branches contain a commit |
| [git discard](git.md#git-discard) | Clear out untracked files but keep a copy |
| [git nuke](git.md#git-nuke) | Throw away unstaged changes and clear out untracked files |
| [gitd](git.md#gitd) | Delete old local branches in bulk |
| [gitstashd](git.md#gitstashd) | Delete stashes older than a month |
| [Short Aliases](git.md#short-aliases) | Type less for common git commands |

## [Worktrees](worktrees.md)

Run these in the terminal to work on several branches at once, each in its own folder.

| Tool | Use it to |
| --- | --- |
| [wtree](worktrees.md#wtree) | Open a branch in its own folder, ready to run |
| [wtpr](worktrees.md#wtpr) | Open someone's PR in its own folder |
| [wtdel](worktrees.md#wtdel) | Delete a worktree and its branch |
| [wtmerge](worktrees.md#wtmerge) | Merge one worktree and delete all the others |
| [git rwt](worktrees.md#git-rwt) | Delete the worktrees Cursor left behind |

## [Claude Code](claude-code.md)

Run these in the terminal. Completion Sound is controlled inside Claude Code.

| Tool | Use it to |
| --- | --- |
| [cc](claude-code.md#cc) | Start Claude Code with short, direct answers and no permission prompts |
| [ccbrain](claude-code.md#ccbrain) | Start Claude Code in my second brain |
| [ccdotfiles](claude-code.md#ccdotfiles) | Start Claude Code in these dotfiles |
| [popus](claude-code.md#popus) | Ask Opus about whatever is on the clipboard |
| [Other Launchers](claude-code.md#other-launchers) | Start Claude Code on Opus, or without permission checks |
| [Completion Sound](claude-code.md#completion-sound) | Hear when Claude is done |

## [Terminal](terminal.md)

Shortcuts that work at any terminal prompt.

| Tool | Use it to |
| --- | --- |
| [Atuin](terminal.md#atuin) | Find a command I ran before |
| [fzf](terminal.md#fzf) | Search for a file, folder, or `Tab` completion |

## [Mac](mac.md)

These run in the background.

| Tool | Use it to |
| --- | --- |
| [Finicky](mac.md#finicky) | Open work links in Chrome and everything else in Dia |
| [Superwhisper Backup](mac.md#superwhisper-backup) | Keep every Superwhisper recording in Dropbox without filling up my Mac |

---

## Adding to These Docs

1. Add an entry to the category's file, using the template below. Each tool gets one `##` section, and everything about it stays inside that section. Keep the part above the first `###` short enough to read in under a minute.
2. Add a row for it to the table above. Start with a verb and describe the result, not how it works.
3. For a new category, create `docs/<category>.md` and add a section for it above.

Leave out `Other ways to use it` and the `###` headings if a tool doesn't need them. Keep install steps in the main README and link to them.

```markdown
## Tool Name

What it does, in one sentence.

**Why:** What it saves me from doing.

**How to use it:**

1. First step
2. Second step

**Other ways to use it:**

| To | Do this |
| --- | --- |
| Another result | Shortcut or option |

### Detail heading

How it behaves, what to do when it fails, and how it works. Use as many `###` headings as needed.

[Setup](../README.md#section) · [Code](../path/to/code)
```
