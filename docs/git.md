# Git

[← All tools](README.md)

- [git pb](#git-pb)
- [git cob](#git-cob)
- [git z](#git-z)
- [gitsb](#gitsb)
- [git wb](#git-wb)
- [git discard](#git-discard)
- [git nuke](#git-nuke)
- [gitd](#gitd)
- [gitstashd](#gitstashd)
- [Short Aliases](#short-aliases)

## git pb

Pushes the current branch, and offers to rebase or force push when that's needed. The name is short for "push branch".

**Why:** No remembering the force push flags, and it tells me when my branch is behind before I push.

**How to use it:**

1. Run `git pb`
2. If the branch is behind `origin/main`, it asks whether to rebase first
3. If the push is rejected, it asks whether to force push. Say yes after a rebase

The default answer to both questions is no. The force push uses `--force-with-lease`, so it stops if someone else pushed to the branch since my last fetch.

If the rebase hits conflicts, fix them, run `git rebase --continue`, then run `git pb` again.

[Code](../scripts/push_branch.sh)

## git cob

Creates a branch from `origin/main` and switches to it.

**Why:** Starts from main without switching to it first.

**How to use it:** Run `git cob <branch>`. Run `git fetch` first to start from the latest main.

It only works in repos whose main branch is called `main`.

[Code](../profiles/.gitconfig)

## git z

Switches back to the previous branch. Run it again to return.

**Why:** Moves between two branches without typing their names.

**How to use it:** Run `git z`.

[Code](../scripts/switch_previous_branch.sh)

## gitsb

Searches my local branches and switches to the one I pick.

**Why:** No typing or copying long branch names.

**How to use it:**

1. Run `gitsb`
2. Type part of the name and press `Enter`

[Code](../profiles/.zshrc)

## git wb

Lists the remote branches that contain a commit. The name is short for "which branch".

**Why:** Shows whether a fix has reached main or a release branch.

**How to use it:** Run `git wb <commit>`. A short hash works.

[Code](../scripts/find_commit_branch.sh)

## git discard

Moves untracked files out of the repo and into `~/dev/git-archives/<repo>-<date>/`.

**Why:** Cleans up the repo like `git clean`, but I can still get the files back.

**How to use it:** Run `git discard`. It doesn't ask first.

Changes to tracked files and ignored files stay where they are. Running it again on the same day uses the same folder, so a file with the same name replaces the earlier copy.

[Code](../scripts/git-archive-untracked)

## git nuke

Throws away unstaged changes to tracked files, then runs [git discard](#git-discard) on untracked files.

**Why:** Clears out a failed experiment in one command.

**How to use it:** Run `git nuke`. It doesn't ask first, and **the changes to tracked files can't be recovered**.

Staged changes stay. To clear those too, run `git restore --staged .` first.

[Code](../profiles/.gitconfig)

## gitd

Deletes local branches in bulk, from a list I can edit first.

**Why:** Clears out old branches without deleting them one at a time.

**How to use it:**

1. Run `gitd`. Every branch except `main` and `master` starts out selected, oldest first
2. Press `Space` to deselect the ones to keep, including the current branch
3. Press `Enter`, then confirm. Press `Esc` to cancel

**Other ways to use it:**

| To | Do this |
| --- | --- |
| List only branches older than six months | `gitd -o` |
| List only matching branches | `gitd -s 'feat/*'` |
| Leave out matching branches | `gitd -e 'release/*' staging` |
| Start with nothing selected | Press `Ctrl + D` in the list |
| Select everything again | Press `Ctrl + A` in the list |

Options can be combined. Put quotes around patterns. The `*` only works at the start or end of a pattern.

### If it stops partway

It stops at the first branch git can't delete, and the branches after it are kept. This happens with the current branch and any branch checked out in a worktree. Run it again without that branch.

### If I delete the wrong branch

It deletes branches even if they aren't merged. Git prints `Deleted branch <name> (was <hash>)`, so run `git branch <name> <hash>` to bring it back.

[Code](../scripts/deleteBranches.sh)

## gitstashd

Deletes stashes older than one month.

**Why:** Clears out forgotten stashes but keeps recent ones.

**How to use it:** Run `gitstashd`, check the list, and press `y`. It deletes everything listed.

[Code](../scripts/deleteOldStashes.sh)

## Short Aliases

Shorter versions of common git commands.

| Type | Runs |
| --- | --- |
| `git s` | `git status` |
| `git co` | `git checkout` |
| `git br` | `git branch` |
| `git cm "message"` | `git commit -m "message"` |
| `git cp <commit>` | `git cherry-pick <commit>` |
| `git r HEAD~3` | `git rebase -i HEAD~3` |
| `git last` | `git log -1 HEAD` |

[Code](../profiles/.gitconfig)
